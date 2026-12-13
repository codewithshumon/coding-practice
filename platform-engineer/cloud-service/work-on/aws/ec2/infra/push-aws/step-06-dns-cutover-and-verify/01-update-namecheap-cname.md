# Step 6 — Mini-Step 6.1: Point Namecheap CNAME DNS to Your Public ALB

**Folder:** `push-aws/step-06-dns-cutover-and-verify/`  
**Cost:** `$0.00`  
**Previous:** [`../step-05-build-bundles-and-init-db/02-run-prisma-db-push-via-ssm.md`](../step-05-build-bundles-and-init-db/02-run-prisma-db-push-via-ssm.md)  
**Next:** [`02-verify-https-health-and-logs.md`](./02-verify-https-health-and-logs.md)

---

## 1. What You Need to Do

1. Print your newly provisioned Public ALB DNS name:
   ```bash
   cd /mnt/D/acoscale-company/voiceseek/infra
   terraform output -raw public_alb_dns_name
   ```
2. Log into **Namecheap → Domain List → `shumon.site` → Manage → Advanced DNS**.
3. Update the existing **`CNAME Record`**:
   * **Host:** `voiceseek`
   * **Value:** `<exact output of terraform output -raw public_alb_dns_name>` (e.g., `voiceseek-prod-alb-xxxxxxxx.us-east-2.elb.amazonaws.com`)
   * **TTL:** `1 min` (or `Automatic`)
4. Save changes.

---

## 2. Why We Are Doing It

* Every time `terraform apply` creates a new `aws_lb.public`, AWS assigns a new ALB DNS string with fresh random numbers.
* Updating your Namecheap `CNAME` points `https://voiceseek.shumon.site` directly to the WAF-protected HTTPS:443 Public ALB, matching your ACM wildcard certificate (`*.shumon.site`).

---

## 3. What Will Happen After Doing It

* Within `1–3 minutes`, DNS propagates globally (`dig +short voiceseek.shumon.site` resolves to the Public ALB's Elastic IPs).
* All browser and webhook traffic for `voiceseek.shumon.site` flows cleanly through WAFv2 → ALB TLS 1.3 → Next.js (`:3000`) & NestJS (`:4000`).
