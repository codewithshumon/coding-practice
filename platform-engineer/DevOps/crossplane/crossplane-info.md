# Crossplane (Kubernetes-Native Cloud Control Plane)

## Short Summary (TL;DR)
* **What it is:** A CNCF Graduated **Kubernetes control-plane framework** that lets you provision and continuously reconcile cloud infrastructure (**AWS RDS, S3, SQS, IAM, VPC** / Azure / GCP) using **Kubernetes CRDs** and GitOps (`Argo CD`), instead of only standalone Terraform runs.
* **How it works:** Platform engineers wrap low-level cloud resources (`Managed Resources`) into simplified internal APIs (**`CompositeResourceDefinition` / XRD** + **`Composition`**)—so app teams just commit a 15-line `PostgreSQLInstance` YAML Claim to Git, and Crossplane + Argo CD provisions a hardened, encrypted, Multi-AZ RDS instance automatically!
* **Real-world production use:** Powers self-service **Internal Developer Platforms (IDPs)** where developers request databases, Redis caches, and S3 buckets via the exact same GitOps/Helm workflow as their apps, with **continuous drift healing** 24/7.
* **Cost:** **Crossplane OSS is `$0.00` (Free & Open Source)**; **Upbound** offers commercial enterprise management/providers.

---

## 1. Crossplane vs. Terraform
* **Terraform:** Runs in CI on `plan`/`apply` (imperative trigger; drift stays until the next CI run). Great for foundational infra (`VPC`, `EKS`, `Organizations`).
* **Crossplane:** Runs **continuously** inside Kubernetes as a reconciliation loop (auto-heals cloud drift immediately!) and turns cloud infrastructure into self-service Kubernetes APIs for developers.
* **Real-World Staff Pattern:** Many orgs use **Terraform** to bootstrap the `VPC` + `EKS` + `Crossplane`, and **Crossplane + Argo CD** for app-level `RDS` / `S3` / `SQS` / `IAM`.

---

## 2. How Does It Work?
1. **XRD + Composition (Platform Team):** Defines a golden `AppDatabase` API that enforces Multi-AZ, KMS encryption, private subnets, and Backup tags by default.
2. **Claim (App Team):** Developer creates a simple 10-line YAML (`size: medium`, `engine: postgres16`) $\rightarrow$ Argo CD syncs $\rightarrow$ Crossplane creates RDS + stores credentials in Kubernetes `Secret` / Secrets Manager.

---

## 3. What Is the Cost?
* **Crossplane OSS & Upbound Official Providers:** **`$0.00` (Free)**.
