# Step 1 — Mini-Step 1.1: Verify AWS CLI Identity, Region & Existing Prerequisites

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `$0.00` (read-only API checks)  
**Next:** [`02-check-or-request-acm-certificate.md`](./02-check-or-request-acm-certificate.md)

---

## 1. What You Need to Do

Run these commands in your terminal to confirm which AWS account you are authenticated to, verify region `us-east-2`, and check whether any old prerequisites (`ACM`, `CodeConnections`, `Golden AMI`) already exist:

```bash
aws sts get-caller-identity
aws configure get region
aws acm list-certificates --region us-east-2 --output table
aws codeconnections list-connections --region us-east-2 --output table
aws ec2 describe-images --owners self --region us-east-2 --output table
```

---

## 2. Why We Are Doing It

* Terraform uses your **local AWS CLI credentials** (`~/.aws/credentials` or IAM Identity Center/SSO) to push API calls into AWS. Running `aws sts get-caller-identity` first guarantees you never accidentally deploy infrastructure into the wrong AWS account or region (`us-east-1` vs `us-east-2`).
* Checking `acm`, `codeconnections`, and `describe-images` tells you immediately which of the 3 external ARNs/IDs in `terraform.tfvars` already exist vs which ones we need to create in Mini-Steps `1.2`–`1.4`.

---

## 3. What Will Happen After Doing It

* **Expected output:**
  * `aws sts get-caller-identity` returns `Account: "043699392309"`.
  * `aws configure get region` returns `us-east-2` (if not, run `aws configure set region us-east-2`).
  * Any existing ACM certificates, GitHub CodeConnections, or owned AMIs print in tables (`Empty` / `[]` means deleted and needs recreation in the next mini-steps).
* **AWS changes made:** **None (`$0.00`)** — all 5 commands are strictly read-only.
