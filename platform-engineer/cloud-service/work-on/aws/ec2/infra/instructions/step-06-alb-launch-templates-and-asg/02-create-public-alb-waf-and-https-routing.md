# Step 6 — Mini-Step 6.2: Create Public ALB, WAFv2 & HTTPS Path Routing (`alb-asg.tf`)

**Folder:** `instructions/step-06-alb-launch-templates-and-asg/`  
**Target File:** [`../../alb-asg.tf`](../../alb-asg.tf) (`L105-L167`)  
**Cost:** Public ALB `~$0.0225/hr` (`~$16/mo`) when applied; `$0.00` local code  
**Previous:** [`01-create-target-groups-and-internal-alb.md`](./01-create-target-groups-and-internal-alb.md)  
**Next:** [`03-create-launch-templates-and-asgs.md`](./03-create-launch-templates-and-asgs.md)

---

## 1. What You Need to Do

1. Create `aws_lb.public` (`internal = false`, `public` subnets, `voiceseek-alb-sg`, `idle_timeout = 60`).
2. Attach `aws_wafv2_web_acl.alb.arn` via `aws_wafv2_web_acl_association.public_alb`.
3. Create `HTTP:80` listener redirecting `HTTP_301` → `HTTPS:443`.
4. Create `HTTPS:443` listener (`ELBSecurityPolicy-TLS13-1-2-2021-06`, `var.acm_certificate_arn`, default → `frontend`) + priority-10 `aws_lb_listener_rule.backend_paths` forwarding `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health` → `backend`.

---

## 2. Why We Are Doing It

* **Single Origin (`https://voiceseek.shumon.site`):** Path-based routing behind one Public ALB eliminates CORS headaches, shares one SSL certificate, and inspects every request through AWS WAFv2.
* **`idle_timeout = 60` + TLS 1.3:** Keeps Socket.IO WebSockets healthy and drops weak TLS 1.0/1.1 ciphers.

---

## 3. What Will Happen After Doing It

* Public traffic enters via WAFv2 → HTTPS:443, automatically upgrading any `http://` visitors with `301`, and splitting UI vs API/WebSocket paths cleanly.
