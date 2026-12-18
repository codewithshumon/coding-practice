# EKS Step 0 — Mini-Step 0.2: Verify & Install Local EKS CLI Tools (`$0.00`)

**Folder:** `eks/step-00-budget-and-prereqs/`  
**Cost:** **`$0.00`** (local tools on your Kali/Debian laptop)  
**Previous:** [`01-create-billing-budget-and-sns.md`](./01-create-billing-budget-and-sns.md)  
**Next:** [`../step-01-eks-vpc-and-subnets/01-vpc-cidr-and-subnets.md`](../step-01-eks-vpc-and-subnets/01-vpc-cidr-and-subnets.md)

---

## 1. Quick Reference Table

| Tool | Purpose in EKS + Jenkins Track | Required? |
|---|---|---|
| **`aws` (v2)** | Manage AWS APIs, ECR login, `update-kubeconfig` | **Yes** (installed) |
| **`terraform`** | Optional IaC reproduction (`Step 11`) or full EKS-via-TF | **Yes** (installed) |
| **`kubectl`** | Inspect Pods, Deployments, Services, Ingresses, Logs | **Yes** |
| **`helm` (v3)** | Install AWS LBC, Karpenter, ESO, Jenkins, ArgoCD, Prometheus | **Yes** |
| **`eksctl`** | Fast EKS helper CLI (optional if using Console/Terraform) | Optional |
| **`docker` + `buildx`** | Local image testing / local Jenkins CI option | Recommended |

---

## 2. Check & Install Missing Tools (Linux `amd64`)

```bash
# Check installed tools
for cmd in aws terraform kubectl helm eksctl docker; do
  command -v "$cmd" >/dev/null 2>&1 && echo "[OK] $cmd" || echo "[MISSING] $cmd"
done

# Install kubectl into ~/.local/bin (no root needed)
mkdir -p ~/.local/bin
KVER=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
curl -fsSL "https://dl.k8s.io/release/${KVER}/bin/linux/amd64/kubectl" -o ~/.local/bin/kubectl
chmod +x ~/.local/bin/kubectl

# Install Helm v3
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Verify versions
kubectl version --client && helm version
```

*(Optional — install `eksctl` only if you want `eksctl` commands: `curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz" && tar -xzf eksctl_Linux_amd64.tar.gz -C ~/.local/bin && rm eksctl_Linux_amd64.tar.gz`.)*

---

## 3. Why & Gotchas
* **`kubectl` version skew rule:** Keep `kubectl` within **±1 minor version** of your EKS cluster Kubernetes version (e.g., `1.31`–`1.32`).
* **Never put `sudo` files inside `/mnt/D/`** — put user binaries in `~/.local/bin` (already on your `PATH`).

---

## 4. Verification & Next Step
Paste `kubectl version --client && helm version`, then proceed to **[`../step-01-eks-vpc-and-subnets/01-vpc-cidr-and-subnets.md`](../step-01-eks-vpc-and-subnets/01-vpc-cidr-and-subnets.md)**.
