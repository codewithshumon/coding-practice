# AWS Observability (CloudWatch Agent, VPC Flow Logs, S3 Logs) & Nginx Reverse Proxy Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Amazon CloudWatch Agent (`amazon-cloudwatch-agent.json`), VPC Flow Logs (`Parquet` + Hive), S3 Access Logs, Nginx Reverse Proxy (`:3000→:3001`, `:4000→:4001`), and `systemd` Service Management

---

## Q1: How do CloudWatch Agent, VPC Flow Logs, S3 Access Logs, Nginx, and `systemd` work together in VoiceSeek, explain everything we configured, how can I easily understand them, and how are they used in real-world production?

### Short Summary

Running production apps without observability means flying blind when something breaks at 3 AM. In VoiceSeek, we layered **4 visibility & traffic-handling components**:
1. **Amazon CloudWatch Agent:** Installed in our Golden AMI, runs on every EC2 (`CloudWatchAgentServerPolicy` + `logs`/`monitoring` PrivateLink endpoints) to ship `/var/log/voiceseek/*.log` plus **RAM & Disk usage** metrics (which standard EC2 hypervisor monitoring **cannot see**!).
2. **VPC Flow Logs (`fl-089b4c208b5288c09`):** Captures `All` VPC IP traffic every `1 minute` in compressed **`Parquet`** format with **Hourly Hive partitions** in `voiceseek-prod-vpc-flow-logs-043699392309`.
3. **S3 Server Access Logging:** Logs every audit access to `voiceseek-prod-media-043699392309` into `s3-access-logs/media/`.
4. **Nginx + `systemd` on EC2:** `systemd` manages `voiceseek-secrets.service` → `voiceseek-{frontend,backend,dialer}.service`, while Nginx fronts Next.js (`:3000→:3001`) and NestJS (`:4000→:4001`) for buffering, timeouts, and security headers.

---

### Detailed Explanation

#### 1. Easy Mental Model: Black Box Recorder + Front Desk Filter

* **VPC Flow Logs = Building Hallway Security Cameras:** Records *who talked to whom* (`10.0.106.211 → RDS 5432 ACCEPT`, or `external IP → 22 REJECT`) without recording private payload contents.
* **CloudWatch Agent = Server Health Telemetry + App Log Shipper:** Watches inside the EC2 room (CPU, Memory %, Disk %, `/var/log/voiceseek/backend.log`) and ships it straight to CloudWatch Logs so logs survive even if an ASG terminates and deletes an unhealthy EC2!
* **Nginx on EC2 = The Shock Absorber in Front of Node.js:** Node.js is single-threaded; slow clients or weird HTTP headers can tie up Node's event loop. Nginx speaks fast HTTP, handles buffering, forwards WebSocket upgrades cleanly, and hands clean requests on `127.0.0.1:4001` / `127.0.0.1:3001` to Node.js.
* **`systemd` = The Watchdog Inside Ubuntu:** Starts `voiceseek-secrets.service` *first* (`Requires=` / `After=`) to populate `/run/voiceseek/*.env`, then starts `voiceseek-backend.service` as the locked-down `voiceseek` user (`Restart=always`).

---

#### 2. Explaining Every Configuration Choice We Made

##### A. VPC Flow Logs (`voiceseek-prod-vpc-flow-logs`)
* **Filter (`All` — `ACCEPT` + `REJECT`):** `ACCEPT` tracks east-west traffic patterns; `REJECT` immediately reveals Security Group or NACL blocks during debugging.
* **`1 minute` Aggregation + `Parquet` + `Hive-compatible` Hourly Partitions:**
  * `Parquet` compresses logs up to ~80% smaller than plain text (lower S3 bill!) and lets **Amazon Athena** query billions of network rows by `/year=.../month=.../day=.../hour=...` in seconds!

##### B. CloudWatch Agent (`deploy/ec2/cloudwatch/amazon-cloudwatch-agent.json`)
* **Why EC2 Needs CloudWatch Agent for RAM & Disk:**
  * AWS's default EC2 CloudWatch metrics (`CPUUtilization`, `NetworkIn`) come from the **AWS Nitro hypervisor outside the VM** — AWS cannot see inside Linux memory or disk usage unless CloudWatch Agent reports `mem_used_percent` and `disk_used_percent`!
* **Why Centralized Log Shipping Matters With ASGs:**
  * Auto Scaling Groups **delete terminated EC2 instances and their EBS volumes**. Without CloudWatch Logs shipping `/var/log/voiceseek/*.log` in real time, a crashed instance's logs vanish forever!

##### C. Nginx + `systemd` (`voiceseek-frontend.conf` & `voiceseek-backend.conf`)
* **Double-Proxy Pattern (`Public ALB → EC2 Nginx :3000/:4000 → Node :3001/:4001`):**
  * Notice in our curl output earlier: `server: nginx` came back even through the ALB!
  * Nginx proxies `/` to `127.0.0.1:3001` (`frontend`) and `127.0.0.1:4001` (`backend`) with `proxy_http_version 1.1`, `Upgrade`/`Connection` WebSocket headers for `socket.io`, and clean `proxy_read_timeout`.
  * Notice Go Dialer (`:8080`) didn't need Nginx because Go's standard `net/http` server already handles massive concurrency and graceful HTTP timeouts natively.

---

#### 3. How Observability & Nginx Are Used in Real-World Production

1. **CloudWatch Alarms → SNS / Slack / PagerDuty:**
   * Teams set alarms on **ALB `HTTPCode_ELB_5XX_Count > 5`**, **Target Group `UnHealthyHostCount >= 1`**, **EC2 `disk_used_percent > 85%`**, and **RDS `FreeStorageSpace < 3 GB`**.
2. **Retention Policies on Log Groups (Cost Control!):**
   * By default, CloudWatch Log Groups keep logs **Forever (`Never expire`)**, slowly growing S3/CloudWatch storage bills. Production teams set **Retention = `14` or `30` days** on app logs and `90+` days only on security/audit logs.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — CloudWatch Detailed Monitoring vs. Agent Custom Metrics:**
  * `Monitoring: Disabled` on our ASG (`1-minute` EC2 hypervisor metrics costs extra) is fine for cost control, while CloudWatch Agent gives us **real memory/disk metrics + app logs**.
* **Gotcha 2 — Inspecting Logs Directly on EC2 vs. CloudWatch:**
  * When an EC2 fails to boot *before* CloudWatch Agent starts (`bootstrap-instance.sh` error), check `/var/log/cloud-init-output.log` via SSM! Once running, check `/var/log/voiceseek/{backend,dialer,frontend}.log` or CloudWatch Logs.
