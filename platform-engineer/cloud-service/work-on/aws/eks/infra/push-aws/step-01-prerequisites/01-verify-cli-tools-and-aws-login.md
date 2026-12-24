# Step 1 — Mini-Step 1.1: Verify AWS CLI, `kubectl`, `helm` & Terraform

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `$0.00`  
**Next:** [`02-verify-reusable-acm-certificate.md`](./02-verify-reusable-acm-certificate.md)

---

## 1. What You Need to Do

Refresh AWS login if expired and verify all CLI tools in one shot:

```bash
aws login --profile default   # skip if session is still active
aws sts get-caller-identity --output table
terraform version
kubectl version --client
helm version
```

---

## 2. Why We Are Doing It

* Prevents `Your session has expired` errors halfway through a 15-minute `terraform apply`.
* Confirms Terraform `>= 1.10.0`, AWS CLI v2, `kubectl`, and `helm` are all on `PATH` before creating anything.

---

## 3. What Will Happen After Doing It

* You see Account `043699392309` (`AccountFullAccessRole`) and `Terraform v1.10.x+` — zero AWS changes made (`$0.00`).
