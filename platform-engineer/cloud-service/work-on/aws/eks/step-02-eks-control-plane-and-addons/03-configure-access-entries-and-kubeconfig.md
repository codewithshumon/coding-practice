# EKS Step 2 — Mini-Step 2.3: Access Entries & Connect `kubectl` (`update-kubeconfig`)

**Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** **`$0.00`**  
**Previous:** [`02-create-eks-cluster-control-plane.md`](./02-create-eks-cluster-control-plane.md)  
**Next:** [`04-install-managed-eks-addons.md`](./04-install-managed-eks-addons.md)

---

## 1. Configure `kubeconfig` Locally

```bash
export AWS_PROFILE=terraform
aws eks update-kubeconfig --region us-east-2 --name voiceseek-eks-prod
kubectl get ns
kubectl get svc -A
```

## 2. Verify / Add EKS Access Entries (Cluster Admin & Jenkins CI)
* Go to **EKS → `voiceseek-eks-prod` → Access → Access entries**:
  * Confirm your creator IAM role (`AccountFullAccessRole`) has **`AmazonEKSClusterAdminPolicy`**.
  * Later in **Step 9**, we will add a least-privilege Access Entry ONLY for **Jenkins** (`voiceseek-prod` namespace edit/deploy — NOT cluster-admin!).

## 3. Gotchas
* **`You must be logged in to the server (Unauthorized)`:** Check `aws sts get-caller-identity` matches the IAM identity registered in EKS Access Entries (and refresh `aws login --profile default` if needed!).

---

## 4. Verification & Next Step
Once `kubectl get ns` shows `default`, `kube-node-lease`, `kube-public`, `kube-system`, proceed to **[`04-install-managed-eks-addons.md`](./04-install-managed-eks-addons.md)**.
