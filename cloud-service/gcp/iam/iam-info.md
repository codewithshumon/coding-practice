# Google Cloud IAM (Identity, Service Accounts & Workload Identity)

## Short Summary (TL;DR)
* **What it is:** GCP's centralized **authentication and authorization** system (the GCP equivalent of **AWS IAM** / **Microsoft Entra ID**)—controls who can do what across `Organization` $\rightarrow$ `Folders` $\rightarrow$ `Projects` $\rightarrow$ `Resources`.
* **How it works:** You bind **Principals** (Google Workspace users/groups, **Service Accounts**, or **Workload Identity Federation**) to **IAM Roles** (`Viewer`, `Storage Object Viewer`, `Secret Manager Secret Accessor`) at the Folder, Project, or Resource level, plus **Organization Policies** as enterprise guardrails.
* **Real-world production use:** **GKE Workload Identity** (Pods authenticate to Secret Manager/GCS without JSON keys!), **GitHub Actions OIDC** via Workload Identity Federation (zero static GCP keys!), and Project-per-environment isolation (`my-app-dev`, `my-app-prod`).
* **Cost:** **`$0.00` (100% Free!)** — GCP IAM, Service Accounts, Workload Identity Federation, and Organization Policies have zero cost.

---

## 1. What Is GCP IAM?
In GCP, **everything lives inside a Project** (not one giant account like AWS), and permissions inherit downward through `Organization` $\rightarrow$ `Folders` (`Prod`, `Non-Prod`) $\rightarrow$ `Projects` $\rightarrow$ `Resources`.

---

## 2. How Does It Work?
1. **Service Accounts (No JSON Keys!):** Never download `service-account-key.json` files! Use **GKE Workload Identity** or **Workload Identity Federation (OIDC)** so Pods and GitHub Actions get short-lived tokens automatically.
2. **IAM Conditions & Deny Policies:** Restrict roles by time, IP, or resource name prefix, and enforce Org Policies (e.g., `constraints/iam.disableServiceAccountKeyCreation`—globally banning static JSON keys!).

---

## 3. How It Is Used in Real-World Production Apps
* **GitHub Actions OIDC $\rightarrow$ GCP:** GitHub exchanges an OIDC token via Workload Identity Federation to push to Artifact Registry and deploy to GKE/Cloud Run—zero exported JSON keys.
* **Separate Projects for Blast Radius:** `voiceseek-dev`, `voiceseek-staging`, and `voiceseek-prod` are separate GCP Projects.

---

## 4. What Is the Cost?
* **GCP IAM, Service Accounts, Workload Identity Federation, Org Policies:** **`$0.00` (100% Free)**.
* **Cloud Identity Free:** Included free for managing developer groups & SSO.
