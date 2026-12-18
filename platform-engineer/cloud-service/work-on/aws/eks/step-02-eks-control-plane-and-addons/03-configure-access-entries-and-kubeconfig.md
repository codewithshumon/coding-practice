# EKS Step 2 — Mini-Step 2.3: Access Entries & Connect `kubectl` (`update-kubeconfig`)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** **`$0.00`**  
**Where to Go:** **EKS → `voiceseek-eks-prod` → `Access` tab → `IAM access entries`** + Laptop terminal  
**Previous:** [`02-create-eks-cluster-control-plane.md`](./02-create-eks-cluster-control-plane.md)  
**Next:** [`04-install-managed-eks-addons.md`](./04-install-managed-eks-addons.md)

---

## 1. Quick Reference Table — EKS Access Entries

| Field | Value | Why |
|---|---|---|
| **Creator IAM Principal** | `AccountFullAccessRole` (auto-created by EKS) | Has **`AmazonEKSClusterAdminPolicy`** (`cluster` scope) |
| **Future Karpenter Node Role (Step 3)** | `KarpenterNodeRole-voiceseek-eks-prod` (`Type = EC2_LINUX`) | Lets Karpenter-launched nodes register cleanly into the cluster |
| **Future Jenkins Role (Step 9)** | Least-privilege **`namespace`-scoped** policy on `voiceseek-prod` | **NEVER** give CI/CD `cluster-admin`! |

---

## 2. Connect Your Laptop `kubectl`

```bash
export AWS_PROFILE=terraform
aws eks update-kubeconfig --region us-east-2 --name voiceseek-eks-prod
kubectl get ns
kubectl get svc -A
```

## 3. Gotchas & Interview Takeaways
* **How `update-kubeconfig` Works:** It writes an `exec` credential plugin calling `aws eks get-token` (short-lived **15-minute** STS presigned bearer token — zero static `kubeconfig` client certs/passwords!).
* **`Unauthorized` Error?** Check `aws sts get-caller-identity` matches the IAM ARN in Access Entries (refresh `aws login --profile default` if needed!).

---

## 4. Verification & Immediate Next Step
Confirm `kubectl get ns` lists `default`, `kube-node-lease`, `kube-public`, `kube-system`, then move to **[`04-install-managed-eks-addons.md`](./04-install-managed-eks-addons.md)**.
