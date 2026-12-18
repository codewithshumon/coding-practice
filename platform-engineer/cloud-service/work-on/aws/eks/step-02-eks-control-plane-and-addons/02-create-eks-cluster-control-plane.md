# EKS Step 2 — Mini-Step 2.2: Create Amazon EKS Control Plane (`voiceseek-eks-prod`)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** **`$0.10/hr` (`~$2.40/day` / `~$73/mo`)** — **CLOCK STARTS NOW!**  
*(Critical Warning: **Extended Support** costs **`$0.60/hr` = `$438/mo`**! Always pick a **Standard Support** version!)*  
**Where to Go:** `Alt+S` → **`EKS`** → **`Clusters`** → **`Create cluster`** (`Custom configuration` — NOT Auto Mode so you learn real production networking/Karpenter/add-ons!)  
**Previous:** [`01-kms-key-and-cluster-iam-role.md`](./01-kms-key-and-cluster-iam-role.md)  
**Next:** [`03-configure-access-entries-and-kubeconfig.md`](./03-configure-access-entries-and-kubeconfig.md)

---

## 1. Quick Reference Table (Every Single Console Screen Field)

| Screen | Exact Console Field Name | Exact Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Cluster name** | **`voiceseek-eks-prod`** | — | Immutable |
| 1 | **Kubernetes version** | Latest **`Standard support`** version (check badge!) | **`$0.10/hr`** (NOT `$0.60/hr`!) | Upgrade 1 minor at a time |
| 1 | **Cluster service role** | **`voiceseek-eks-cluster-role`** | `$0.00` | Immutable |
| 1 | **Cluster authentication mode** | **`EKS API`** *(modern standard; replaces legacy `aws-auth` ConfigMap!)* | `$0.00` | Can migrate `ConfigMap → API`, never back |
| 1 | **Secrets encryption** | **`Turn on`** → **`alias/voiceseek-eks-kms`** | Included | One-way ON |
| 2 | **VPC** | **`voiceseek-eks-vpc`** | `$0.00` | Immutable |
| 2 | **Subnets** | **`3` Private App Subnets (`2a`, `2b`, `2c`)** | `$0.00` | Limited updates |
| 2 | **Security groups** | *(Leave default empty or select custom cluster SG)* | `$0.00` | Immutable |
| 2 | **Cluster endpoint access** | **`Public and private`** *(restrict Public CIDR to `<YOUR_IP>/32`!)* | `$0.00` | Mutable anytime |
| 3 | **Control plane logging** | Turn ON **`API server`**, **`Audit`**, **`Authenticator`** *(skip `Controller`/`Scheduler` in lab to save log bytes; ALL 5 in prod)* | CW log ingestion | Mutable anytime |
| 4 | **Add-ons** | Check **`vpc-cni`**, **`coredns`**, **`kube-proxy`**, **`eks-pod-identity-agent`**, **`aws-ebs-csi-driver`** *(or install in Step 2.4)* | `$0.00` software | Mutable anytime |

---

## 2. Field-by-Field Deep Explanation

### Field: `Cluster authentication mode` → `EKS API`
* **Why:** Lets IAM **Access Entries** manage Kubernetes RBAC natively via AWS APIs.
* **Everything You Need to Know:** Legacy `aws-auth` ConfigMap breaks clusters with 1 bad YAML indentation! **EKS API** prevents lockout and integrates cleanly with Terraform & Jenkins.

### Field: `Cluster endpoint access` → `Public and private` (with `/32` CIDR!)
* **Why:** Worker nodes & Pods communicate with the API server over the **private** VPC endpoint, while your laptop (`kubectl`/`helm`) reaches the API server securely from your IP `/32` without needing a VPN bastion in this lab!
* **Everything You Need to Know:** In regulated enterprise production, set **`Private` only** and connect via AWS Client VPN, Direct Connect, or SSM Bastion.

### Field: `Extended Support` Trap (`$0.60/hr`)
* **Everything You Need to Know:** AWS charges **6× more (`$0.60/hr` = `~$438/mo`)** for older Kubernetes versions in Extended Support! Always check the version badge shows **`Standard support`**.

---

## 3. Verification & Immediate Next Step
1. Wait **~10–12 minutes** until Status turns **`Active`**.
2. Save the **Cluster security group ID** (needed in Step 3 Karpenter tag `karpenter.sh/discovery = voiceseek-eks-prod` and Step 5 RDS SG!).
3. Proceed to **[`03-configure-access-entries-and-kubeconfig.md`](./03-configure-access-entries-and-kubeconfig.md)**.
