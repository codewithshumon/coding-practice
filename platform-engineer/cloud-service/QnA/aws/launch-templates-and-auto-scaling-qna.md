# AWS Launch Templates & Auto Scaling Groups (ASG) Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Launch Templates (`voiceseek-frontend-lt`, `voiceseek-backend-lt`, `voiceseek-dialer-lt`), Auto Scaling Groups (`voiceseek-*-asg`), `EC2+ELB` Health Checks, Target Tracking Scaling, KMS Service-Linked Role, and Instance Refresh

---

## Q1: What are Launch Templates and Auto Scaling Groups (ASG), how do they work together, explain everything we configured across `frontend`, `backend`, and `dialer`, how can I easily understand them, and how are they used in real-world production?

### Short Summary

* A **Launch Template (`lt-...`)** is the **immutable blueprint** describing *how* to launch 1 EC2 instance (which **Golden AMI**, **instance type `t4g.micro`**, **Security Group**, **IAM Instance Profile**, **IMDSv2 hardening**, **`Role` tag**, and **User-Data boot script**).
* An **Auto Scaling Group (`asg`)** is the **fleet manager** that uses that Launch Template to keep `Min (1) .. Max (3)` healthy instances running across multiple Availability Zones (`private-app-2a/2b/2c`), automatically **replacing dead instances** (`EC2 + ELB` health checks) and **adding/removing capacity** when CPU crosses `60%`.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Cookie Cutter & the Bakery Manager

* **Golden AMI (`ami-096aab03fcd2eeab9`)** = Pre-baked dough recipe (Ubuntu 24.04 ARM64, Node 22, Nginx, AWS CLI, CloudWatch Agent).
* **Launch Template (`voiceseek-backend-lt`)** = The **cookie cutter + assembly instructions** (*"Use `t4g.micro`, put on `voiceseek-backend-sg`, attach `voiceseek-backend-ec2-role`, label `Role=backend`, and run `bootstrap-instance.sh` from S3 on boot"*).
* **Auto Scaling Group (`voiceseek-backend-asg`)** = The **bakery manager** watching the counter 24/7:
  * *"Rule: always keep at least `1` cookie (`Min=1`), up to `3` (`Max=3`), spread across ovens `2a`, `2b`, `2c`."*
  * If oven `2b` burns out or fails its ELB `/health` check → manager throws away the bad EC2 and immediately boots a fresh one from the Launch Template into `2a` or `2c`.
  * If customer rush pushes average CPU over `60%` → manager adds another EC2 (`Desired: 1 → 2`) and registers it into `voiceseek-backend-tg` automatically.

---

#### 2. How Launch Templates & ASGs Work Under the Hood

1. **Launch Template Versioning (`v1`):**
   * Launch Templates are free (`$0.00`) and versioned (`v1`, `v2`, ...). You can roll forward or roll back a fleet by changing the Launch Template version on an ASG without touching running servers manually.
2. **IMDSv2 + `Allow tags in instance metadata`:**
   * Setting **`IMDSv2: Required` (`hop limit = 1`)** blocks SSRF metadata theft, while **`Allow tags in instance metadata = Enable`** lets `bootstrap-instance.sh` and `fetch-secrets.sh` query `http://169.254.169.254/latest/meta-data/tags/instance/Role` (`frontend` | `backend` | `dialer`) so **one Golden AMI** automatically configures all 3 tiers.
3. **ASG Multi-AZ Scheduling & `Balanced best effort`:**
   * When an ASG launches an EC2, it checks capacity across `private-app-2a`, `private-app-2b`, and `private-app-2c`. If 1 AZ hits temporary `t4g.micro` capacity limits (which happened to us once in `us-east-2b`), `Balanced best effort` automatically falls back to another AZ (`us-east-2c`) instead of failing!
4. **Target Tracking Scaling (`CPU = 60%`, `Warmup = 180s`):**
   * Works like a thermostat: ASG continuously watches CloudWatch `CPUUtilization`. Above `60%`, it adds instances; below `60%`, it scales back down (respecting `Min=1` and `Max=3`). `180s` warmup prevents newly booting instances from skewing the CPU average while running `bootstrap-instance.sh`.

---

#### 3. Everything We Configured Across VoiceSeek's 3 Tiers

| Resource | Launch Template | Auto Scaling Group | Subnets / Target Group / Scaling |
|---|---|---|---|
| **Frontend** | `voiceseek-frontend-lt` (`lt-08e120b4ed216a2a8`) | `voiceseek-frontend-asg` | Private App `2a/2b/2c` → `voiceseek-frontend-tg` → `1/1/3`, `CPU 60%`, `EC2+ELB` `300s` grace |
| **Backend** | `voiceseek-backend-lt` (`lt-036f48c8aa0b1db03`) | `voiceseek-backend-asg` | Private App `2a/2b/2c` → `voiceseek-backend-tg` → `1/1/3`, `CPU 60%`, `EC2+ELB` `300s` grace |
| **Dialer** | `voiceseek-dialer-lt` (`lt-03c31f07b1ae17f2c`) | `voiceseek-dialer-asg` | Private App `2a/2b/2c` → `voiceseek-dialer-tg` → `1/1/3`, `CPU 60%`, `EC2+ELB` `300s` grace |

* **Common Security/FinOps Settings on All 3:**
  * `ami-096aab03fcd2eeab9`, `t4g.micro` (ARM64), **no SSH key pair**, `IMDSv2 V2 only`, `hop=1`, User-Data S3 bootstrap (`voiceseek-prod-deploy-artifacts-043699392309`).
  * Tags: `Name=voiceseek-<tier>-asg` (*Tag new instances*: **No** so instances keep `Name=voiceseek-<tier>-ec2` from the Launch Template), `Environment=prod`, `Project=voiceseek`, `Tier=<tier>`.

---

#### 4. How Launch Templates & ASGs Are Used in Real-World Production

1. **Zero-Downtime Deployments (`Instance Refresh`):**
   * Instead of SSHing into running EC2s to run `git pull` (which drifts servers over time), immutable-infrastructure teams trigger an **ASG Instance Refresh** (`MinHealthyPercentage = 100%` or `50%`). ASG boots new instances pulling the latest `bundle.tar.gz` from S3, waits for ELB **`Healthy`**, then drains (`30s`) and terminates old instances!
2. **Mixed Instance Policies (On-Demand + Spot):**
   * Production ASGs often run `Base = 1` On-Demand (`Min=1`) for baseline availability and burst extra capacity (`2..10`) on **Spot instances** (`70%` cheaper) across multiple ARM64 families (`t4g.micro`, `t4g.small`, `c7g.medium`).
3. **Warm Pools / Pre-Baked App AMIs:**
   * If `bootstrap-instance.sh` takes >2 minutes under heavy traffic spikes, teams bake the app artifact directly into a new AMI version in CI/CD (`lt v1 → v2`) or attach an **ASG Warm Pool** (`Stopped` instances) for sub-30-second scale-out.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — ASG Uses `AWSServiceRoleForAutoScaling` to Decrypt KMS AMIs:**
  * Even if your EC2 IAM Role has KMS access, **EC2 instances are launched by the ASG Service-Linked Role**, NOT your EC2 role! Because our Golden AMI EBS volume uses `voiceseek-prod-kms`, we had to add `AWSServiceRoleForAutoScaling` to `voiceseek-prod-kms` Key Users — otherwise ASG failed with `Client.InvalidKMSKey.InvalidState`!
* **Gotcha 2 — Never Leave `HealthCheck` / `ReplaceUnhealthy` Suspended:**
  * Temporarily suspending `HealthCheck` and `ReplaceUnhealthy` on `voiceseek-dialer-asg` stopped ASG from deleting our failing instance while we inspected `/var/log/voiceseek/dialer.log` via SSM — **but you must remove both from `Suspended processes` afterward**, or self-healing stays off!
* **Gotcha 3 — `EC2` Health Check Alone Is Not Enough:**
  * Always turn on **`ELB` health checks** (`EC2, ELB`) with a realistic **Grace Period (`300s`)**; otherwise ASG keeps routing to an EC2 whose Linux OS is up even after Node.js or Go crashed!
