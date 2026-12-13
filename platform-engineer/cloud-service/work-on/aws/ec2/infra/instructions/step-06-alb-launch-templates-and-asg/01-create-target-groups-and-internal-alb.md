# Step 6 — Mini-Step 6.1: Create 3 Target Groups & Internal Dialer ALB (`alb-asg.tf`)

**Folder:** `instructions/step-06-alb-launch-templates-and-asg/`  
**Target File:** [`../../alb-asg.tf`](../../alb-asg.tf) (`L1-L103`)  
**Cost:** Internal ALB `~$0.0225/hr` (`~$16/mo`) when applied; `$0.00` local code  
**Previous:** [`../step-05-storage-and-managed-data/03-create-elasticache-valkey-and-ssm-url.md`](../step-05-storage-and-managed-data/03-create-elasticache-valkey-and-ssm-url.md)  
**Next:** [`02-create-public-alb-waf-and-https-routing.md`](./02-create-public-alb-waf-and-https-routing.md)

---

## 1. What You Need to Do

1. Create `aws_lb_target_group.tiers` (`for_each = local.target_groups`) for `frontend` (`:3000`, `/`), `backend` (`:4000`, `/health`, `lb_cookie` stickiness), and `dialer` (`:8080`, `/health`), with `deregistration_delay = 30`.
2. Create `aws_lb.internal` (`internal = true`, `private_app` subnets, `voiceseek-internal-alb-sg`) + `HTTP:8080` listener forwarding to `dialer` TG.
3. Publish `"http://${aws_lb.internal.dns_name}:8080"` into `aws_ssm_parameter.dialer_url` (`/voiceseek/prod/dialer-url`).

---

## 2. Why We Are Doing It

* **`deregistration_delay = 30`:** Matches `systemd`'s `TimeoutStopSec=35` so rolling deployments drain in-flight HTTP/Twilio calls in 30s instead of waiting AWS's 300s default.
* **Sticky `lb_cookie` on Backend:** Guarantees Socket.IO HTTP long-polling upgrades cleanly to WebSockets on the exact same Backend EC2 instance.
* **SSM Service Discovery (`/voiceseek/prod/dialer-url`):** Backend EC2s never need hardcoded Dialer IPs or manual ALB DNS edits.

---

## 3. What Will Happen After Doing It

* NestJS Backend resolves `DIALER_SERVICE_URL` automatically through the PrivateLink `ssm` endpoint and distributes calls across healthy Go Dialer instances.
