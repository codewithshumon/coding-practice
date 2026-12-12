# AWS Golden AMI, HashiCorp Packer & Graviton ARM64 Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Immutable Golden AMI (`ami-096aab03fcd2eeab9`), HashiCorp Packer (`voiceseek-base.pkr.hcl`), Zero-SSH SSM Building, and ARM64 Graviton (`t4g.micro`)

---

## Q1: What is a Golden AMI and HashiCorp Packer, how does building an AMI over SSM work, explain everything we configured in `voiceseek-base.pkr.hcl`, how can I easily understand it, and how is it used in real-world production?

### Short Summary

A **Golden AMI (Amazon Machine Image)** is a **pre-baked, hardened, reusable OS snapshot** containing everything your servers need before any app starts (OS security patches, Node.js 22, Nginx, AWS CLI v2, CloudWatch Agent, non-login `voiceseek` user, and kernel tuning). **HashiCorp Packer** automates building that AMI from code (`voiceseek-base.pkr.hcl`): it boots a temporary EC2 in your private subnet, installs packages over **SSM Session Manager** (with **0 open SSH ports**), snapshots the EBS disk encrypted with **`voiceseek-prod-kms`**, and terminates the builder EC2 automatically.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Master Restaurant Kitchen Template

* **Standard Canonical Ubuntu AMI (`099720109477`):** An empty concrete shell room. Every time your Auto Scaling Group adds a new server, it would waste 5–10 minutes installing `apt upgrade`, Node 22, Nginx, AWS CLI, and CloudWatch Agent from scratch (and break if `deb.nodesource.com` has a hiccup during a traffic spike!).
* **Packer = The Automated Contractor:** Runs once, takes the empty Ubuntu 24.04 ARM64 shell, installs every dependency identically, creates a non-login system user (`voiceseek`), sets up `/opt/voiceseek` and RAM-only `/run/voiceseek` (`tmpfiles.d`), cleans temp files, takes a **photograph (`ami-096aab03fcd2eeab9`)**, and tears down the temporary build room.
* **Golden AMI (`voiceseek-prod-base-v1-1796843065`):** Your **pre-built master blueprint**. Frontend, Backend, and Dialer ASGs all launch from this exact same AMI in seconds and only pull their lightweight compiled app bundle (`<tier>/bundle.tar.gz`) from S3!

---

#### 2. How Packer + SSM Build Works Under the Hood

1. **`source "amazon-ebs"` launches a temporary `t4g.micro` EC2** in `voiceseek-prod-private-app-2a` (`associate_public_ip_address = false`) with:
   * **`voiceseek-packer-sg` (`sg-05fa5430d66cce900`):** **`0` Inbound rules** — not even port `22` is open!
   * **`voiceseek-packer-builder-role`:** Gives the builder EC2 `AmazonSSMManagedInstanceCore` permission to register with SSM PrivateLink endpoints (`ssm`, `ssmmessages`, `ec2messages`).
2. **Zero-SSH Provisioning (`ssh_interface = "session_manager"`):**
   * Packer uses `session-manager-plugin` on your CloudShell machine to tunnel SSH over AWS SSM's encrypted HTTPS WebSocket control plane — **no public IP, no Bastion host, no firewall hole**.
3. **`provisioner "shell"` runs deterministically** (`inline_shebang = "/bin/bash -e"`):
   * Waits for `cloud-init`, patches Ubuntu 24.04, installs `postgresql-client`, `Node.js 22` (`22.24.0`), `Nginx` (removes default site), `AWS CLI v2 ARM64`, `Amazon CloudWatch Agent ARM64`.
   * Creates system user `voiceseek` (`/usr/sbin/nologin`), directories (`/opt/voiceseek/{frontend,backend,dialer}`, `/var/log/voiceseek`), `/etc/tmpfiles.d/voiceseek.conf` (`d /run/voiceseek 0750 voiceseek voiceseek -`), and `sysctl` tuning (`somaxconn = 4096`, `tcp_tw_reuse = 1`, `fs.file-max = 2097152`).
   * Cleans `apt` caches and `~/.bash_history` so the AMI stays lean and clean.
4. **Encrypted Snapshot (`encrypt_boot = true`):**
   * Packer stops the instance, creates a KMS-encrypted EBS snapshot (`voiceseek-prod-kms`), registers `ami-096aab03fcd2eeab9`, and deletes the temporary instance & keypair.

---

#### 3. Why ARM64 Graviton (`t4g.micro`) Instead of x86 (`t3.micro`)?

* **~20%–40% better price/performance:** `t4g.micro` (`2 vCPUs, 1 GiB RAM` ARM64) is AWS's custom Graviton2 processor — lower hourly rate (`~$0.0084/hr` vs `t3.micro` `~$0.0104/hr`), faster Node.js/Go throughput per dollar, and Free Tier eligible (`750 hrs/mo` trial).
* **Important Architecture Match:** Because EC2 runs `arm64`, **everything** in our stack must match `arm64`:
  * Ubuntu `ubuntu-noble-24.04-arm64-server-*`
  * AWS CLI `aarch64` & CloudWatch Agent `arm64`
  * CodeBuild `aws/codebuild/amazonlinux-aarch64-standard:3.0` (`GOARCH=arm64`, native `bcrypt` `.node` bindings!)

---

#### 4. How Golden AMIs Are Used in Real-World Production

1. **Layered Base AMI vs. App-Baked AMI:**
   * **VoiceSeek pattern (Base Golden AMI + S3 artifact pull):** Rebuild Packer monthly for OS CVEs (`v1 → v2`), while app code deploys in ~1–2 minutes via S3 + ASG Instance Refresh.
   * **High-scale/Sub-minute Autoscaling pattern (App-Baked AMI):** CI/CD runs Packer on every release merge so ASGs boot with code already inside the AMI in ~30 seconds (no S3 pull needed at scale-out).
2. **Automated Monthly AMI Pipelines (`EC2 Image Builder` or Scheduled Packer):**
   * Enterprises schedule Packer or AWS EC2 Image Builder every month on Patch Tuesday, run automated compliance tests (CIS benchmarks / InSpec), publish the new AMI ID to SSM Parameter Store (`/golden-ami/ubuntu-24.04-arm64`), and trigger ASG refreshes.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Never Share an AMI Build Without `IMDSv2`:**
  * Setting `metadata_options { http_tokens = "required" }` inside `voiceseek-base.pkr.hcl` bakes IMDSv2 enforcement directly into the AMI metadata itself!
* **Gotcha 2 — Cross-Arch `node_modules` Break (`bcrypt`):**
  * Copying `node_modules` compiled on an x86_64 laptop onto an ARM64 `t4g.micro` crashes native C++ addons (`bcrypt`, `sharp`). That's why our CodeBuild container runs on native **ARM64** (`amazonlinux-aarch64-standard:3.0`).
