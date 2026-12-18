# EKS Step 2 — Mini-Step 2.1: Create KMS Key (`etcd` Secrets) & EKS Cluster IAM Role

**Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** KMS Key = **`$1/mo`** (`~$0.0014/hr`, prorated) | IAM Role = **`$0.00`**  
**Where to Go:** `Alt+S` → **`KMS`** (`Create key`) and **`IAM`** → **`Roles`** (`Create role`)  
**Previous:** [`../step-01-eks-vpc-and-subnets/03-vpc-endpoints-and-flow-logs.md`](../step-01-eks-vpc-and-subnets/03-vpc-endpoints-and-flow-logs.md)  
**Next:** [`02-create-eks-cluster-control-plane.md`](./02-create-eks-cluster-control-plane.md)

---

## 1. KMS Key for Kubernetes Envelope Encryption

| # | Field Name | Value to Put | Why |
|---|---|---|---|
| 1 | **Key type / usage** | `Symmetric` / `Encrypt and decrypt` | Encrypts Kubernetes `Secret` objects inside `etcd` |
| 2 | **Alias** | **`alias/voiceseek-eks-kms`** | Reused for EKS `etcd`, RDS, ElastiCache, EBS & Jenkins/Cosign |
| 3 | **Automatic key rotation** | **Enabled** (`365` days) | Enterprise compliance standard |

---

## 2. EKS Cluster IAM Role

| # | Field Name | Value to Put |
|---|---|---|
| 1 | **Trusted entity / Use case** | `AWS service` → **`EKS`** → **`EKS - Cluster`** |
| 2 | **Managed Policy** | **`AmazonEKSClusterPolicy`** *(plus `AmazonEKSVPCResourceController` for SG-for-Pods if needed)* |
| 3 | **Role name** | **`voiceseek-eks-cluster-role`** |

---

## 3. Gotchas & Interview Takeaways
* **Why Encrypt Kubernetes `etcd` with KMS?** By default Kubernetes stores `Secret` values merely **base64-encoded** (not encrypted!) in `etcd`. Enabling **Envelope Encryption with your own KMS CMK** protects secrets at rest even if underlying control-plane storage were compromised.

---

## 4. Verification & Next Step
Confirm `alias/voiceseek-eks-kms` is `Enabled` and `voiceseek-eks-cluster-role` exists, then move to **[`02-create-eks-cluster-control-plane.md`](./02-create-eks-cluster-control-plane.md)**.
