# Helm (Kubernetes Package Manager)

## Short Summary (TL;DR)
* **What it is:** The standard **package manager & templating engine for Kubernetes**—bundles `Deployment`, `Service`, `Ingress`, `HPA`, `PDB`, and `ServiceAccount` manifests into one reusable, versioned **Helm Chart**.
* **How it works:** Go templates (`templates/*.yaml` + `_helpers.tpl`) combine with environment override files (`values.yaml`, `values-dev.yaml`, `values-prod.yaml`) and `--set` flags to render clean Kubernetes YAML, tracking releases and enabling 1-command **`helm rollback`**.
* **Real-world production use:** Packages internal microservices (`polyglot-api/`) for multi-environment GitOps (Argo CD) and installs third-party cluster add-ons (`ingress-nginx`, `kube-prometheus-stack`, `cert-manager`, `external-secrets`).
* **Cost:** **`$0.00` (100% Free, CNCF Graduated Open Source)**; OCI Helm charts store cleanly inside ECR/ACR/Artifact Registry.

---

## 1. What Is Helm?
**Helm** is to Kubernetes what `apt` or `npm` is to Linux/Node.js. It eliminates copy-pasting YAML across `dev`, `staging`, and `prod` while providing versioned releases and instant rollbacks.

---

## 2. How Does It Work?
1. **Chart Structure:** `Chart.yaml` (metadata/version), `values.yaml` (defaults), `templates/` (Go-templated K8s manifests).
2. **Validation:** `helm lint` + `helm template` catch syntax/schema errors in CI before touching a cluster.
3. **Lifecycle:** `helm upgrade --install` deploys idempotently; `helm history` + `helm rollback <release> <rev>` reverts broken releases in seconds.

---

## 3. How It Is Used in Real-World Production Apps
* **Helm + Argo CD:** CI bumps `tag` in `values-prod.yaml` (or `Chart.yaml`), and Argo CD renders the Helm chart and syncs it into EKS/AKS/GKE.

---

## 4. What Is the Cost?
* **Helm CLI & Open-Source Charts:** **`$0.00` (Free)**.
