# Step 6 — Mini-Step 6.2: Verify Live HTTPS, `301` Redirect & CloudWatch Logs

**Folder:** `push-aws/step-06-dns-cutover-and-verify/`  
**Cost:** Included in running stack  
**Previous:** [`01-update-namecheap-cname.md`](./01-update-namecheap-cname.md)  
**Next:** [`../step-07-teardown-cost-control/01-empty-versioned-s3-buckets-and-destroy.md`](../step-07-teardown-cost-control/01-empty-versioned-s3-buckets-and-destroy.md)

---

## 1. What You Need to Do

Run these live verification checks from your laptop terminal:

```bash
# 1. Verify DNS points to your Public ALB
dig +short voiceseek.shumon.site

# 2. Verify HTTP:80 redirects 301 -> HTTPS:443
curl -I http://voiceseek.shumon.site

# 3. Verify Frontend Next.js SSR root (expect HTTP/2 200)
curl -I https://voiceseek.shumon.site/

# 4. Verify Backend + DB + Valkey + Dialer end-to-end health
curl -sS https://voiceseek.shumon.site/health; echo ""

# 5. Verify CloudWatch Agent log groups are receiving EC2 logs
aws logs describe-log-groups --log-group-name-prefix /voiceseek/prod/ec2/ --region us-east-2 --output table
```

Open **`https://voiceseek.shumon.site`** in your browser and test login/dashboard!

---

## 2. Why We Are Doing It

* Confirms **all 3 tiers + VPC + Security Groups + WAFv2 + ACM SSL + RDS + ElastiCache + Internal ALB + CloudWatch** are working end-to-end as one production system.

---

## 3. What Will Happen After Doing It

* `http://` returns `HTTP/1.1 301 Moved Permanently` → `https://voiceseek.shumon.site:443/`.
* `https://voiceseek.shumon.site/` returns `HTTP/2 200`.
* `/health` returns `{"success":true,"data":{"status":"ok","db":"connected","redis":"connected","dialer":"connected"}}`.
* CloudWatch lists active log streams under `/voiceseek/prod/ec2/{backend,dialer,frontend,nginx-error}`.
