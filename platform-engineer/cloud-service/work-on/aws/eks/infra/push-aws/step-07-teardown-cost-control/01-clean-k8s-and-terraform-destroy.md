# Step 7 — Mini-Step 7.1: Clean K8s-Managed Resources & `terraform destroy` (`$0.00/hr`)

**Folder:** `push-aws/step-07-teardown-cost-control/`  
**Cost:** Returns your AWS account to **`$0.00/hr`**!  
**Previous:** [`../step-06-dns-cutover-and-verify/02-verify-https-health-and-optional-stacks.md`](../step-06-dns-cutover-and-verify/02-verify-https-health-and-optional-stacks.md)

---

## 1. What You Need to Do

Delete any **non-Terraform** Kubernetes objects (`Ingress`, `NodeClaims`, `PVCs`) *first* so AWS LBC/Karpenter/EBS CSI release their ALB and EBS volumes cleanly — then run `terraform destroy`:

```bash
# 1. Remove Ingresses & dynamic resources created outside Terraform
kubectl delete ingress --all -n voiceseek-prod --ignore-not-found
kubectl delete nodeclaims --all --ignore-not-found
kubectl delete pvc --all -A --ignore-not-found
sleep 30

# 2. Destroy the entire Terraform-managed EKS stack!
cd /mnt/D/acoscale-company/voiceseek/eks-infra
terraform destroy
```

*(Note: `force_delete = true` on ECR and `force_destroy = true` on S3 mean zero manual repo/bucket emptying is required!)*

---

## 2. Why We Are Doing It

* Prevents orphaned ALBs or EBS volumes (created by Jenkins/LBC outside Terraform state) from blocking VPC/subnet deletion during `terraform destroy`.
* Stops **every single hourly AWS charge** (`EKS`, `NAT GW`, `EIP`, `EC2`, `EBS`, `RDS`, `Valkey`, `Secrets`) in one command!

---

## 3. What Will Happen After Doing It

* Terraform reports **`Destroy complete!`** and your reusable `$0.00` ACM wildcard cert (`*.shumon.site`) + GitHub CodeConnection remain untouched.
