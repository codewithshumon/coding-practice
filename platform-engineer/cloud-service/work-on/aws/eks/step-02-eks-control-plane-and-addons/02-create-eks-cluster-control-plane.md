# EKS Step 2 — Mini-Step 2.2: Create Amazon EKS Control Plane (`voiceseek-eks-prod`)

**Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** **`$0.10/hr` (`~$2.40/day` / `~$73/mo`)** — **CLOCK STARTS NOW!** *(NEVER select Extended Support — that costs `$0.60/hr` = `$438/mo`!)*  
**Where to Go:** `Alt+S` → **`EKS`** → **`Clusters`** → **`Create cluster`** (Custom configuration)  
**Previous:** [`01-kms-key-and-cluster-iam-role.md`](./01-kms-key-and-cluster-iam-role.md)  
**Next:** [`03-configure-access-entries-and-kubeconfig.md`](./03-configure-access-entries-and-kubeconfig.md)

---

## 1. Quick Reference Table (Every Screen Field)

| # | Exact Console Field Name | Value to Put | Cost |
|---|---|---|---|
| 1 | **Cluster name** | **`voiceseek-eks-prod`** | — |
| 2 | **Kubernetes version** | Latest **Standard Support** version (e.g. `1.31` / `1.32` / `1.33` — check badge!) | `$0.10/hr` (vs `$0.60/hr` Extended!) |
| 3 | **Cluster service role** | **`voiceseek-eks-cluster-role`** | `$0.00` |
| 4 | **Cluster authentication mode** | **`EKS API and ConfigMap`** (or **`EKS API`** — modern best practice!) | `$0.00` |
| 5 | **Secrets encryption** | **`Turn on`** → **`alias/voiceseek-eks-kms`** | Included |
| 6 | **VPC** | **`voiceseek-eks-vpc`** | `$0.00` |
| 7 | **Subnets** | **`3` Private App Subnets (`2a`, `2b`, `2c`)** *(do NOT put nodes/control-plane ENIs in isolated data subnets!)* | `$0.00` |
| 8 | **Cluster endpoint access** | **`Public and private`** *(restrict Public CIDR to your laptop IP `/32`! Paid prod uses `Private` + VPN/Bastion)* | `$0.00` |
| 9 | **Control plane logging** | **`audit`**, **`authenticator`**, **`api`** *(all 5 in paid prod)* | CloudWatch ingestion |

---

## 2. Why & Gotchas
* **Always use `EKS API` (Access Entries) over legacy `aws-auth` ConfigMap:** One bad typo in `aws-auth` locks everyone out of the cluster! EKS Access Entries (`API`) let IAM manage Kubernetes RBAC cleanly with zero ConfigMap lockouts.
* **Extended Support Trap (`$438/mo`):** Before clicking Create, confirm the K8s version explicitly says **Standard support**, NOT Extended support.
* **Cluster creation takes ~10–12 minutes.**

---

## 3. Verification & Next Step
Wait until Status shows **`Active`**, then go to **[`03-configure-access-entries-and-kubeconfig.md`](./03-configure-access-entries-and-kubeconfig.md)**.
