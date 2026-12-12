# Mini-Step 8.1: Update `voiceseek.shumon.site` CNAME & Verify Live HTTPS

**Step:** Step 8 — DNS Cutover & End-to-End Verification (`step-08-dns-verification`)  
**Mini-Step:** `8.1`  
**Previous:** [12-create-frontend-asg.md](../step-07-alb-launch-templates-asg/12-create-frontend-asg.md)

---

## Why `voiceseek.shumon.site` Showed `NXDOMAIN`
- Namecheap (`dns1.registrar-servers.com` / `dns2.registrar-servers.com`) currently has `voiceseek.shumon.site` CNAME pointing to the **old deleted ALB** (`voiceseek-prod-alb-1014916095.us-east-2.elb.amazonaws.com` from the previous Fargate project).
- Our newly created EC2 Public ALB (**`voiceseek-prod-alb`**) has a brand-new DNS name.

---

## Exact Steps

1. **Copy the new Public ALB DNS name:**
   - AWS Console → **EC2 → Load Balancers → `voiceseek-prod-alb`** → **Details** tab → copy **DNS name** (`voiceseek-prod-alb-<NEW_ID>.us-east-2.elb.amazonaws.com`).
2. **Update Namecheap DNS:**
   - Log into **Namecheap** → **Domain List → `shumon.site` → Manage → Advanced DNS**.
   - Find the **`CNAME Record`** for **Host** = `voiceseek`.
   - Replace **Value** with the new `voiceseek-prod-alb-<NEW_ID>.us-east-2.elb.amazonaws.com` (TTL: `Automatic` or `1 min`), and click the **green checkmark** to save *(Cost: `$0.00`)*.
3. **Verify DNS + Live HTTPS:**
   - Run `dig +short voiceseek.shumon.site @1.1.1.1` (should resolve to IPs!).
   - Open **`https://voiceseek.shumon.site`** and **`https://voiceseek.shumon.site/health`** in your browser!
