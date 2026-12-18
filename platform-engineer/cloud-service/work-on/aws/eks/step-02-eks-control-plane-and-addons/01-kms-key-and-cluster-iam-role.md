# EKS Step 2 — Mini-Step 2.1: Create KMS Key (`etcd` Encryption) & Cluster IAM Role

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** KMS Key = **`$1/mo`** (`~$0.0014/hr`, prorated) | IAM Role = **`$0.00`**  
**Where to Go:** `Alt+S` → **`KMS`** (`Customer managed keys → Create key`) AND **`IAM`** → **`Roles`** (`Create role`)  
**Previous:** [`../step-01-eks-vpc-and-subnets/03-vpc-endpoints-and-flow-logs.md`](../step-01-eks-vpc-and-subnets/03-vpc-endpoints-and-flow-logs.md)  
**Next:** [`02-create-eks-cluster-control-plane.md`](./02-create-eks-cluster-control-plane.md)

---

## 1. Quick Reference Table — KMS Key (`voiceseek-eks-kms`)

| # | Exact Console Field Name | Exact Value to Put | Cost | Mutability |
|---|---|---|---|---|
| 1 | **Key type** | **`Symmetric`** | `$1/mo` | Immutable |
| 2 | **Key usage** | **`Encrypt and decrypt`** | `$0.00` | Immutable |
| 3 | **Alias** | **`voiceseek-eks-kms`** (`alias/voiceseek-eks-kms`) | `$0.00` | Mutable (re-pointable) |
| 4 | **Key administrators / users** | Your IAM role (`AccountFullAccessRole`) | `$0.00` | Mutable |
| 5 | **Key rotation** | **Enable automatic rotation** (`365` days) | Free (first 2 rotations) | Mutable |

*(Note: Use a **new** alias `alias/voiceseek-eks-kms` so it never collides with EC2's pending-deletion KMS key!)*

---

## 2. Quick Reference Table — EKS Cluster IAM Role (`voiceseek-eks-cluster-role`)

| # | Exact Console Field Name | Exact Value to Put | Cost | Mutability |
|---|---|---|---|---|
| 1 | **Trusted entity type** | **`AWS service`** | `$0.00` | Mutable |
| 2 | **Service / Use case** | **`EKS`** → **`EKS - Cluster`** | `$0.00` | Mutable |
| 3 | **Permissions policy** | **`AmazonEKSClusterPolicy`** *(pre-selected)* | `$0.00` | Mutable |
| 4 | **Role name** | **`voiceseek-eks-cluster-role`** | `$0.00` | Immutable |

---

## 3. Field-by-Field Deep Explanation

### Why Encrypt Kubernetes `etcd` with a Customer-Managed KMS Key?
* **Why:** By default, Kubernetes stores `Secret` objects inside `etcd` merely **base64-encoded** (reversible in 1 command, NOT encrypted!). Enabling KMS Envelope Encryption encrypts the data encryption key inside AWS KMS.
* **Everything You Need to Know:** Must be enabled **during cluster creation** (or via separate API step later; you cannot un-encrypt `etcd` once turned on).

### Role: `voiceseek-eks-cluster-role`
* **Why:** Lets the **AWS EKS Control Plane** create ENIs inside your VPC subnets, manage security groups, and publish CloudWatch control-plane logs on your behalf.
* **Everything You Need to Know:** Separate from the **Worker Node IAM Role** (Step 3) and **Pod Identity Roles** (Step 4) — never merge them!

---

## 4. Verification & Immediate Next Step
Confirm `alias/voiceseek-eks-kms` is **`Enabled`** and `voiceseek-eks-cluster-role` appears under IAM Roles, then go to **[`02-create-eks-cluster-control-plane.md`](./02-create-eks-cluster-control-plane.md)**.
