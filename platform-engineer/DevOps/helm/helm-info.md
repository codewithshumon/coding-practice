# Helm (Kubernetes Package Manager)

## Short Summary (TL;DR)
* **What it is:** The standard **package manager & Go-templating engine for Kubernetes**—bundles `Deployment`, `Service`, `Ingress`, `HPA`, `PDB`, and `ServiceAccount` into one reusable, versioned **Helm Chart**.
* **How it works:** Combines `templates/*.yaml` + `_helpers.tpl` with base `values.yaml`, environment files (`-f values-prod.yaml`), and `--set` overrides to render valid Kubernetes YAML while tracking release revisions for 1-command **`helm rollback`**.
* **Real-world production use:** Packages internal microservice stacks for `dev`/`staging`/`prod` (synced by Argo CD) and installs cluster add-ons (`ingress-nginx`, `kube-prometheus-stack`, `cert-manager`, `external-secrets`).
* **Cost:** **`$0.00` (100% Free & Open Source, CNCF Graduated)**.

---

## 1. What Is Helm?
**Helm** eliminates copy-pasting raw YAML across environments. One parameterized chart deploys `dev` (1 replica, no HPA/PDB) and `prod` (2–5 replicas, HPA, PDB, strict rate limits).

---

## 2. How Does It Work?
1. **Chart Layout:** `Chart.yaml` (`apiVersion: v2`, `version`, `appVersion`), `values.yaml` (defaults), `templates/` (Go templates).
2. **Precedence Order:** `values.yaml` $\rightarrow$ `-f values-prod.yaml` $\rightarrow$ `--set key=val` (highest).
3. **Validation & Rollback:** `helm lint` + `helm template` validate locally in CI; `helm upgrade --install` deploys idempotently; `helm rollback <release> <rev>` reverts broken releases instantly.

---

## 3. How It Is Used in Real-World Production Apps
* **Helm + Argo CD:** CI bumps image tags in `values-prod.yaml` (or OCI chart versions in ECR/ACR), and Argo CD renders and syncs the chart into Kubernetes.

---

## 4. What Is the Cost?
* **Helm CLI & Community Charts:** **`$0.00` (Free)**.
