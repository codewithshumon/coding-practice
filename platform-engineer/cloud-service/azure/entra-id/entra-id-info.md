# Microsoft Entra ID (Identity, RBAC & Managed Identities)

## Short Summary (TL;DR)
* **What it is:** Microsoft's cloud identity, SSO, and RBAC platform (formerly **Azure Active Directory / Azure AD** — the Azure equivalent of **AWS IAM + IAM Identity Center**).
* **How it works:** Controls human logins (SSO + MFA + Conditional Access) and workload identities (**Managed Identities** + **Workload Identity / OIDC**), granting least-privilege **Azure RBAC** roles (`Reader`, `Contributor`, `Key Vault Secrets User`) at Management Group, Subscription, Resource Group, or Resource scope.
* **Real-world production use:** Passwordless auth for AKS Pods (**Workload Identity**), **OIDC Federation** for GitHub Actions/Azure Pipelines (zero client secrets!), and RBAC for AKS cluster access (`az aks get-credentials`).
* **Cost:** **Entra ID Free (included with every Azure account)** covers basic users, groups, RBAC, Managed Identities, and OIDC = **`$0.00`**; **Entra ID P1 (`$6/user/mo`)** and **P2 (`$9/user/mo`)** add Conditional Access and Privileged Identity Management (PIM).

---

## 1. What Is Microsoft Entra ID?
**Microsoft Entra ID** is the single identity backbone across Azure, Microsoft 365, and Kubernetes (AKS). Every Azure API call and `kubectl` command against AKS can be authenticated and audited through Entra ID.

---

## 2. How Does It Work?
1. **Azure RBAC Hierarchy:** `Management Group` $\rightarrow$ `Subscription` $\rightarrow$ `Resource Group` $\rightarrow$ `Resource`. Permissions inherit downward.
2. **Managed Identities (Zero Secrets!):**
   * **System-Assigned** (tied to 1 VM/App) or **User-Assigned** (shared across AKS Pods via **Workload Identity**).
   * Workloads request short-lived OAuth tokens from Azure IMDS/OIDC—no passwords or expiring service principal secrets!
3. **PIM (Privileged Identity Management — P2):** Engineers have `Reader` by default and elevate to `Contributor` for 2 hours with MFA + justification during incidents.

---

## 3. How It Is Used in Real-World Production Apps
* **GitHub Actions OIDC $\rightarrow$ Azure:** GitHub workflow exchanges an OIDC token for an Azure token to push to ACR and deploy to AKS—zero `AZURE_CREDENTIALS` JSON secrets!
* **AKS + Entra ID RBAC:** Developers log in with `kubelogin` using corporate SSO; prod clusters grant read-only Kubernetes RBAC by default.

---

## 4. What Is the Cost?
* **Entra ID Free:** **`$0.00`** (Managed Identities, Workload Identity, OIDC, basic RBAC, Security Defaults MFA).
* **Entra ID P1:** **`$6/user/month`** (Conditional Access, dynamic groups).
* **Entra ID P2:** **`$9/user/month`** (PIM just-in-time admin elevation, Risk-based MFA).
