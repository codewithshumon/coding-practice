# EKS Step 1 — Mini-Step 1.3: VPC Endpoints (`S3` Free Gateway + Optional PrivateLink)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-01-eks-vpc-and-subnets/`  
**Cost:** S3 Gateway = **`$0.00`** | Interface Endpoints = `~$0.01/hr` each *(Lab tip: create **only S3 Gateway `$0.00`** right now to save `~$0.08/hr`, or add Interface Endpoints in Phase 3 Terraform / enterprise prod!)*  
**Where to Go in AWS Console:** **`VPC`** → **`Endpoints`** → **`Create endpoint`**  
**Previous:** [`02-subnet-tags-and-nat-gateway.md`](./02-subnet-tags-and-nat-gateway.md)  
**Next:** [`../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md`](../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md)

---

## 1. Quick Reference Table — S3 Gateway Endpoint (`$0.00` — Always Create!)

| # | Exact Console Field Name | Exact Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Name tag** | **`voiceseek-eks-s3-endpoint`** | `$0.00` | Mutable |
| 2 | **Service category** | **`AWS services`** | `$0.00` | Immutable |
| 3 | **Service Name** | **`com.amazonaws.us-east-2.s3`** (Type: **`Gateway`**) | **`$0.00`** | Immutable |
| 4 | **VPC** | **`voiceseek-eks-vpc`** | `$0.00` | Immutable |
| 5 | **Route tables** | Check **`voiceseek-eks-private-app-rt`** | `$0.00` | Mutable |
| 6 | **Policy** | **`Full access`** | `$0.00` | Mutable |

---

## 2. Optional Enterprise Interface Endpoints (`~$0.01/hr` each — Add in Prod / Phase 3)
* First create SG **`voiceseek-eks-vpce-sg`** (Inbound: `TCP 443` from `10.10.0.0/16`).
* Create Interface Endpoints across **3 Private App Subnets** with **Enable DNS name = Checked**:
  * `ecr.api` & `ecr.dkr` (private container image pulls)
  * `sts` (EKS Pod Identity / IRSA token calls)
  * `secretsmanager` (External Secrets Operator sync)
  * `ssm`, `ssmmessages`, `ec2messages` (zero-SSH node debugging)
  * `logs` (Fluent Bit / CloudWatch Container Insights)

---

## 3. Field-by-Field Deep Explanation

### Why `S3 Gateway Endpoint` Matters Massively for EKS
* **Amazon ECR stores all container image layers inside Amazon S3!** Without this `$0.00` Gateway endpoint, every single `docker pull` / Pod scale-out pays `$0.045/GB` through your NAT Gateway.
* **Everything You Need to Know:** Always attach it to `voiceseek-eks-private-app-rt` so AWS injects a free prefix-list route (`pl-... → vpce-...`) automatically.

---

## 4. Verification & Immediate Next Step
Confirm `voiceseek-eks-s3-endpoint` is **`Available`** and appears in `voiceseek-eks-private-app-rt` Routes, then move to **[`../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md`](../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md)**.
