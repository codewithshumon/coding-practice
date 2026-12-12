# AWS SSM Session Manager (Zero-SSH Access) Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Zero-SSH Bastion-Free Server Access (`AmazonSSMManagedInstanceCore`), PrivateLink Endpoints (`ssm`, `ssmmessages`, `ec2messages`), Packer SSH-over-SSM, and Audited Debugging

---

## Q1: What is AWS Systems Manager (SSM) Session Manager, how did we use it without SSH keys or Bastion hosts, how does it work under the hood, how can I easily understand it, and how is it used in real-world production?

### Short Summary

**SSM Session Manager** lets authorized engineers open an interactive shell (or port-forward tunnel) into private EC2 instances **directly through AWS IAM and HTTPS — with zero public IPs, zero Bastion EC2 servers, zero `.pem` SSH key files, and zero port `22` rules in any Security Group**. We used it twice:
1. **Step 5 (Packer):** Packer built our Golden AMI inside a Private Subnet (`voiceseek-packer-sg` with **`0` inbound rules**) using `ssh_interface = "session_manager"`.
2. **Step 7 (Live Debugging & Migrations):** We opened shells into `i-08896ee9a578d4e42` (Dialer) and `i-0888d166b115092f6` (Backend) straight from the AWS Console to check `/var/log/voiceseek/*.log` and run `./node_modules/.bin/prisma db push`.

---

### Detailed Explanation

#### 1. Easy Mental Model: Building With No Front Door Key vs. Escorted Intercom

* **Traditional SSH + Bastion Setup (Risky & Expensive):**
  * You pay for an extra **Bastion EC2** sitting in a Public Subnet with port `22` open to the internet.
  * Attackers hammer port `22` 24/7. If a developer leaks their `.pem` private key, attackers get inside. You also don't easily know *which commands* someone ran once logged in.
* **SSM Session Manager (Modern AWS Standard):**
  * Your EC2 instances sit in **Private Subnets** with **zero inbound ports from the internet**.
  * Instead of *you knocking inward on port 22*, the EC2's **SSM Agent reaches outward (`TCP 443`)** to AWS over your private VPC endpoints and asks: *"Does an IAM-authorized engineer have an active session for me?"*
  * Every login is verified by **AWS IAM**, works right in the browser (or `aws ssm start-session`), and leaves zero SSH keys on laptops!

---

#### 2. How SSM Session Manager Works Under the Hood (4 Requirements)

For SSM Session Manager to work on a private EC2 (like `i-08896ee9a578d4e42`), 4 pieces connect together:
1. **SSM Agent on EC2:** Pre-installed in official Ubuntu AWS AMIs (`amazon-ssm-agent` snap/service).
2. **IAM Role Managed Policy (`AmazonSSMManagedInstanceCore`):** Attached to `voiceseek-packer-builder-role`, `voiceseek-frontend-ec2-role`, `voiceseek-backend-ec2-role`, and `voiceseek-dialer-ec2-role`.
3. **3 PrivateLink Interface Endpoints (`voiceseek-vpce-sg` allowing `TCP 443` from `10.0.0.0/16`):**
   * `ssm` (control-plane API / parameter store)
   * `ssmmessages` (bidirectional WebSocket terminal stream)
   * `ec2messages` (Run Command / session agent communication)
4. **Engineer's Browser / CLI + `session-manager-plugin`:** CloudShell or AWS Console opens a TLS WebSocket to AWS SSM → AWS relays encrypted commands over `ssmmessages` PrivateLink directly to the EC2!

---

#### 3. How SSM Session Manager Is Used in Real-World Production

1. **Eliminates Bastion Hosts & SSH Key Rotation Forever (`$0.00` Agent Cost):**
   * Saves Bastion EC2 bills and eliminates "shared `.pem` file" security audit failures.
2. **Full Session Audit Logging (SOC2 / ISO 27001):**
   * Production teams enable SSM **Session Logging** to an encrypted S3 bucket or CloudWatch Log Group — every single keystroke and command output during an incident investigation is recorded automatically with the engineer's IAM identity!
3. **Private Port Forwarding (`AWS-StartPortForwardingSessionToRemoteHost`):**
   * Need a local SQL GUI (`DBeaver` / `pgAdmin`) to query private RDS `voiceseek-prod-db`? Instead of making RDS public, engineers tunnel `localhost:5432 → Backend EC2 → RDS:5432` securely via SSM for 15 minutes and close it when done!

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Why `Connect → Session Manager` Can Be Greyed Out:**
  * Almost always one of 3 things: (a) Instance IAM Role is missing `AmazonSSMManagedInstanceCore`, (b) EC2 Security Group blocks outbound `TCP 443` (or PrivateLink `voiceseek-vpce-sg` blocks `10.0.0.0/16` inbound `443`), or (c) instance just booted (`<60s`) and `amazon-ssm-agent` hasn't finished registering yet.
* **Gotcha 2 — Default SSM Shell User & Session Timeout:**
  * SSM logs in as `ssm-user` (with passwordless `sudo`), NOT `voiceseek`. Remember when running Prisma (`./node_modules/.bin/prisma db push`), we explicitly ran `sudo -u voiceseek ...` so we didn't leave root-owned files inside `/opt/voiceseek/backend`!
