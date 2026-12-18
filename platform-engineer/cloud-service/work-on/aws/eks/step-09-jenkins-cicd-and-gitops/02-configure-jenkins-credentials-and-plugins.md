# EKS Step 9 — Mini-Step 9.2: Configure Jenkins Plugins, Ephemeral Agents & Least-Privilege Auth

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-09-jenkins-cicd-and-gitops/`  
**Cost:** **`$0.00`**  
**Previous:** [`01-choose-jenkins-host-and-install.md`](./01-choose-jenkins-host-and-install.md)  
**Next:** [`03-create-declarative-jenkinsfile-and-ecr-push.md`](./03-create-declarative-jenkinsfile-and-ecr-push.md)

---

## 1. Required Credentials in Jenkins (`Manage Jenkins → Credentials`)

| Credential ID | Kind | Value | Why Least-Privilege |
|---|---|---|---|
| **`github-voiceseek-token`** | Username / Password (Fine-grained GitHub PAT or GitHub App) | Scoped ONLY to `acoscale/voiceseek` (+ `voiceseek-gitops` if using ArgoCD) | Never use personal classic full-repo tokens! |
| **AWS Auth (Option A — EKS)** | **NONE needed!** | Bound automatically via **EKS Pod Identity** (`jenkins-agent-sa` → `voiceseek-jenkins-agent-role`) | **Zero static `AKIA` keys stored inside Jenkins!** |
| **AWS Auth (Option B/C)** | `AWS Credentials` plugin (only if outside EKS) | Scoped IAM user/role strictly for `ecr:*` push | Prefer Pod Identity/Instance Profile whenever possible |

## 2. Create Least-Privilege Jenkins Agent `ServiceAccount` & EKS Access Entry
* **`ServiceAccount`:** `jenkins-agent-sa` inside namespace `jenkins`.
* **Pod Identity:** Already bound in Step 4 to `voiceseek-jenkins-agent-role` (`ecr:GetAuthorizationToken`, `ecr:BatchCheckLayerAvailability`, `ecr:PutImage`, `ecr:InitiateLayerUpload`, `ecr:UploadLayerPart`, `ecr:CompleteLayerUpload` ONLY on `arn:aws:ecr:us-east-2:043699392309:repository/voiceseek/*`).
* **Kubernetes RBAC (`Role` + `RoleBinding`):** If Jenkins runs `helm upgrade` directly (instead of ArgoCD GitOps), grant `jenkins-agent-sa` access **ONLY to namespace `voiceseek-prod`** (NEVER `cluster-admin`!).

---

## 3. Verification & Next Step
Confirm `jenkins-agent-sa` exists and `github-voiceseek-token` is saved, then write your `Jenkinsfile` in **[`03-create-declarative-jenkinsfile-and-ecr-push.md`](./03-create-declarative-jenkinsfile-and-ecr-push.md)**.
