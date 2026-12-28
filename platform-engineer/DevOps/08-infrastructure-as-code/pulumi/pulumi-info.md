# Pulumi (Infrastructure as Code in General-Purpose Languages)

## Short Summary (TL;DR)
* **What it is:** A modern **Infrastructure as Code (IaC)** platform that lets you define cloud and Kubernetes infrastructure using real programming languages (**TypeScript, Python, Go, C#, Java**) instead of HCL or YAML.
* **How it works:** Your code declares cloud resources using Pulumi SDKs; the Pulumi engine computes a diff (`pulumi preview`), stores encrypted state (Pulumi Cloud or self-managed S3/GCS/Azure Blob), and applies changes (`pulumi up`).
* **Real-world production use:** Platform teams who prefer strong typing, loops, unit tests, and reusable classes/packages in TypeScript/Python/Go—plus sharing languages between app and infra teams.
* **Cost:** **Pulumi CLI & OSS SDKs are `$0.00` (Free & Open Source)**; Pulumi Cloud has a free tier for individuals (paid per resource/credit for teams).

---

## 1. What Is Pulumi?
Pulumi brings full software engineering tooling—IDE autocomplete, type checking, native `if`/`for` logic, functions, and unit testing—directly to cloud infrastructure provisioning.

---

## 2. How Does It Work?
1. **Stacks & Projects:** Manage `dev`, `staging`, and `prod` environments as separate **stacks** with encrypted per-stack config (`pulumi config set --secret`).
2. **State Backends:** Use **Pulumi Cloud** (managed locking/RBAC/audit) or a self-managed backend (S3, GCS, Azure Blob) for full control.
3. **Providers & Interop:** Supports AWS, Azure, GCP, Kubernetes, Cloudflare, and can even reuse Terraform providers via bridging.

---

## 3. How It Is Used in Real-World Production Apps
* **App + Infra Synergy:** Teams write both microservices and their cloud/K8s infrastructure in TypeScript or Go, validating infra policies with unit tests in CI before `pulumi up`.

---

## 4. What Is the Cost?
* **Pulumi CLI + Self-Managed State:** **`$0.00` (Free)**.
* **Pulumi Cloud:** Free for individual developers; Team/Enterprise priced by resource usage.
