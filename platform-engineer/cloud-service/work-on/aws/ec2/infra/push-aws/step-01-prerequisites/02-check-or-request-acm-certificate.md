# Step 1 — Mini-Step 1.2: Check or Request Wildcard ACM SSL Certificate (`*.shumon.site`)

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `$0.00` (Public ACM certificates attached to ALB/CloudFront are 100% free)  
**Previous:** [`01-verify-aws-cli-and-region.md`](./01-verify-aws-cli-and-region.md)  
**Next:** [`03-check-or-authorize-github-connection.md`](./03-check-or-authorize-github-connection.md)

---

## 1. What You Need to Do

* **If `aws acm list-certificates --region us-east-2` already showed an `ISSUED` cert for `*.shumon.site` / `shumon.site`:**
  1. Copy its **`CertificateArn`** (`arn:aws:acm:us-east-2:043699392309:certificate/...`) — you're already done!
* **If no ACM certificate exists (you deleted it):**
  1. Open AWS Console (`us-east-2` Ohio) → **Certificate Manager (ACM)** → **Request a certificate** → **Request a public certificate**.
  2. Add Domain names: `shumon.site` and `*.shumon.site`.
  3. Validation method: **`DNS validation - recommended`** → click **Request**.
  4. Copy the CNAME Name & Value from ACM and verify/add them in **Namecheap → Advanced DNS** (or if the same validation CNAME already exists in Namecheap from before, ACM validates automatically in `2–5 min`).
  5. Verify from terminal:
     ```bash
     aws acm list-certificates --region us-east-2 --certificate-statuses ISSUED --output table
     ```

---

## 2. Why We Are Doing It

* `alb-asg.tf` creates the Public ALB HTTPS:443 listener using `certificate_arn = var.acm_certificate_arn`. AWS rejects HTTPS listeners if the certificate is `PENDING_VALIDATION` or doesn't exist in `us-east-2`.
* Keeping ACM DNS validation outside Terraform (or pre-issued) prevents `terraform apply` from blocking/timing out waiting on manual Namecheap DNS edits.

---

## 3. What Will Happen After Doing It

* Once Status changes from `Pending validation` → **`Issued`**, you have a valid `acm_certificate_arn` ready for `terraform.tfvars`.
* **Cost:** `$0.00/mo` (stays free even when no ALB is attached).
