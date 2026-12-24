# Step 1 — Mini-Step 1.2: Verify Reusable ACM Wildcard Certificate (`*.shumon.site`)

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `$0.00` (ACM public certificates are free!)  
**Previous:** [`01-verify-cli-tools-and-aws-login.md`](./01-verify-cli-tools-and-aws-login.md)  
**Next:** [`03-prepare-github-pat-for-jenkins.md`](./03-prepare-github-pat-for-jenkins.md)

---

## 1. What You Need to Do

Confirm your existing `shumon.site` / `*.shumon.site` ACM certificate in `us-east-2` is `ISSUED`:

```bash
aws acm list-certificates --region us-east-2 \
  --query "CertificateSummaryList[*].[DomainName,Status,CertificateArn]" \
  --output table
```

Copy the ARN (`arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-45f4-45dc-8948-db01464c5246`) for `terraform.tfvars`.

---

## 2. Why We Are Doing It

* Both `voiceseek.shumon.site` and optional `jenkins.shumon.site` share this **single free wildcard cert** on the ALB HTTPS listener (`443`) — no need to re-verify DNS records in Namecheap!

---

## 3. What Will Happen After Doing It

* You confirm the cert is `ISSUED` and ready to paste into `acm_certificate_arn`.
