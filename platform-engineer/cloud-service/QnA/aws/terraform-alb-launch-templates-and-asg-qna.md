# Terraform ALBs, Launch Templates, `user_data` Escaping & ASG Rollouts Q&A

**Provider:** Terraform (`hashicorp/aws`) + `Elastic Load Balancing (ALB)` / `EC2 Launch Templates` / `Auto Scaling`  
**Topic:** `instance_metadata_tags = "enabled"`, Escaping `$${...}` in `user_data`, `update_default_version = true` + `"$Latest"` + `instance_refresh`, `tag { propagate_at_launch = true }`, and Target Group `deregistration_delay` + `lb_cookie` Stickiness

---

## Q1: Why must `alb-asg.tf` enable `instance_metadata_tags = "enabled"` and escape `$${BUCKET}` inside `user_data`, how do `update_default_version = true` + `"$Latest"` + `instance_refresh` work together for zero-downtime rollouts, and why do ASGs require `tag { propagate_at_launch = true }` instead of `tags = {}`?

### Short Summary

Inside [`alb-asg.tf`](file:///mnt/D/acoscale-company/voiceseek/infra/alb-asg.tf#L140-L220), **`instance_metadata_tags = "enabled"`** unlocks the IMDSv2 `/latest/meta-data/tags/instance/Role` endpoint so `fetch-secrets.sh` detects `frontend`, `backend`, or `dialer` at boot without extra IAM `ec2:DescribeTags` calls. Inside `user_data`, Bash variables like `${BUCKET}` must be escaped as **`$${BUCKET}`** because Terraform treats single `${...}` inside heredocs as HCL interpolation!

Meanwhile, pairing **`update_default_version = true`** on `aws_launch_template` with **`version = "$Latest"`** and **`instance_refresh { strategy = "Rolling" }`** on `aws_autoscaling_group` lets Terraform automatically roll out new Golden AMIs or User-Data with **zero downtime (`min_healthy_percentage = 100`, `max_healthy_percentage = 200`)**. And unlike normal AWS resources, `aws_autoscaling_group` requires **`tag { propagate_at_launch = true }`** blocks so EC2 instances inherit `Name` and `Role` tags on boot.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Auto-Updating Car Factory Line

* **`instance_metadata_tags = "enabled"` = Putting the Car Model Sticker Inside the Dashboard:**
  * Every EC2 runs the exact same Golden AMI and `fetch-secrets.sh` script. When `fetch-secrets.sh` asks local IMDSv2 (`169.254.169.254`) *"what `Role` tag is stamped on me?"*, AWS blocks tag reads by default unless `instance_metadata_tags = "enabled"` is turned on!
* **`$${BUCKET}` vs `${each.key}` = Two Languages Sharing `${...}`:**
  * Terraform renders `user_data` first, then passes the text to Linux `bash` at EC2 boot.
  * `${each.key}` (single `$`) = filled by **Terraform** (`backend`) before sending to AWS.
  * `$${BUCKET}` (double `$$`) = Terraform strips one `$` and hands literal `${BUCKET}` to **Linux Bash** on the EC2 instance!
* **`update_default_version` + `"$Latest"` + `instance_refresh` = Hot-Swapping Factory Cars Without Stopping Traffic:**
  * Updating `var.golden_ami_id` creates Launch Template Version `2`, flips Default → `2`, and `instance_refresh` boots healthy new v2 instances **before** draining old v1 instances (`min_healthy_percentage = 100`, `max_healthy_percentage = 200`).
* **`tag { propagate_at_launch = true }` = Printing Tags onto Every Child VM:**
  * Standard `tags = {}` only tags the ASG container itself; `aws_autoscaling_group` uses explicit `tag {}` blocks with `propagate_at_launch = true` so `Name` and `Role` flow down to every spawned EC2!

---

#### 2. How `alb-asg.tf` Works Under the Hood

1. **Target Groups & Socket.IO Stickiness (`aws_lb_target_group.tiers`):**
   * `deregistration_delay = 30` matches `systemd`'s `TimeoutStopSec=35` so in-flight HTTP requests and Twilio dialer calls drain cleanly without waiting AWS's slow `300s` default.
   * `backend` sets `stickiness { enabled = true, type = "lb_cookie", cookie_duration = 86400 }` so Socket.IO HTTP long-polling upgrades to WebSocket on the same EC2 node.
2. **Internal ALB → SSM Parameter → Backend Boot Order:**
   * `aws_lb.internal` creates `voiceseek-dialer-internal-alb:8080`, `aws_ssm_parameter.dialer_url` saves its DNS to `/voiceseek/prod/dialer-url`, and `aws_autoscaling_group.tiers` uses `depends_on` so Backend EC2s never boot before `/voiceseek/prod/dialer-url`, RDS, and Valkey are ready!
3. **Public ALB HTTPS Path Routing + WAFv2:**
   * `HTTP:80` sends `HTTP_301` → `HTTPS:443`.
   * `HTTPS:443` terminates TLS (`ELBSecurityPolicy-TLS13-1-2-2021-06`) via `var.acm_certificate_arn`, routes `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health` (priority `10`) → `backend`, and falls through to `frontend`.

---

#### 3. Explaining Everything We Configured (`alb-asg.tf`)

| Resource / Setting | Exact Configuration | Why We Chose It |
|---|---|---|
| **`aws_lb_target_group.tiers`** | `frontend` (`:3000`, `/`), `backend` (`:4000`, `/health`, Sticky), `dialer` (`:8080`, `/health`) | Exact health paths + `deregistration_delay = 30` fast zero-downtime drains. |
| **`aws_lb.internal` + SSM** | `internal = true`, `:8080`, publishes `/voiceseek/prod/dialer-url` | Zero hardcoded internal DNS; Backend discovers Dialer ALB automatically on boot. |
| **`aws_lb.public` + WAF** | `idle_timeout = 60`, `301` redirect `80 → 443`, WAFv2 attached | Enforces TLS 1.3 and Layer-7 WAF inspection on all public traffic. |
| **`aws_launch_template.tiers`** | `t4g.micro`, KMS `20 GiB gp3`, `http_tokens = "required"`, `instance_metadata_tags = "enabled"` | Enforces IMDSv2 against SSRF while letting `fetch-secrets.sh` read `Role` tags locally. |
| **`aws_autoscaling_group.tiers`** | `1`–`3` instances, `ELB` health checks (`180s` grace), `Rolling` `instance_refresh`, CPU `60%` | Zero-downtime AMI/User-Data rollouts + automatic ELB unhealthy instance replacement. |

---

#### 4. How ALBs, Launch Templates & ASGs Are Managed in Real-World Production

1. **Variable-Driven `min_size` / `desired_capacity` per Environment:**
   * Real production sets `min_size = 2` (1 per AZ across `2a`/`2b`) so an AZ outage or single-node reboot never causes downtime, while `dev`/`staging` passes `min_size = 1` via `.tfvars`.
2. **`create_before_destroy` on Target Groups & Launch Templates:**
   * If you ever change a Target Group's `port` or `protocol` (`ForceNew`), adding `lifecycle { create_before_destroy = true }` prevents Terraform from trying to delete a Target Group still attached to a live ALB Listener.
3. **Packer + GitHub Actions/CodePipeline AMI Promotion:**
   * In full immutable infrastructure, Packer builds a new AMI ID, passes it as `-var="golden_ami_id=ami-..."` to Terraform, and `aws_autoscaling_group`'s `instance_refresh` replaces the fleet with zero SSH logins!

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Unescaped `${VAR}` Inside Terraform `user_data`:**
  * Writing `BUCKET="abc"; echo "${BUCKET}"` without `$$` causes Terraform to fail `validate` with `Invalid reference: A reference to "BUCKET" is invalid`! Always use `$${VAR}` for runtime shell variables inside Terraform heredocs.
* **Gotcha 2 — Forgetting `instance_metadata_tags = "enabled"`:**
  * Even if you propagate `Role = backend` onto the EC2 instance, `curl http://169.254.169.254/latest/meta-data/tags/instance/Role` returns **404** unless Launch Template `metadata_options` explicitly sets `instance_metadata_tags = "enabled"`.
* **Gotcha 3 — `health_check_type = "EC2"` vs `"ELB"`:**
  * Leaving default `"EC2"` means an instance with crashed Node.js (`502`) stays `InService` forever because AWS only checks the VM hypervisor! Always set **`health_check_type = "ELB"`** with enough `health_check_grace_period` (`180s`).
