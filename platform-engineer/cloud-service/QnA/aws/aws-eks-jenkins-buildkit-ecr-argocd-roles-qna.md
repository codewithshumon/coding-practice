# Jenkins + BuildKit (CI) vs. Amazon ECR (Registry) vs. ArgoCD (CD) Q&A

**Services:** Jenkins Controller, Rootless BuildKit (`moby/buildkit:rootless`), Trivy, Amazon ECR, ArgoCD (`GitOps`), Amazon EKS (`v1.37`)  
**Topic:** Clear Separation of Roles Between `CI` (Build), Container Registry (Store), and `CD` (Deploy), When You Need ArgoCD vs. Jenkins `kubectl apply`, and How All 3 Fit Together in Real-World Production

---

## Q1: What exact job does each tool do — Jenkins + BuildKit, Amazon ECR, and ArgoCD?

### Short Summary

```text
Jenkins + BuildKit  ──►  BUILDS the Docker image  (CI)
Amazon ECR          ──►  STORES the Docker image  (warehouse)
ArgoCD              ──►  DEPLOYS it into EKS & keeps it matching Git  (CD)
```

They do **not** overlap — each solves one clear stage of getting code from GitHub into live EKS Pods!

---

### Detailed Explanation

| Tool | Stage | Simple Analogy | Exact Job in VoiceSeek |
|---|---|---|---|
| **Jenkins + Rootless BuildKit** *(+ Trivy)* | **CI** *(Continuous Integration)* | **The Factory** | Clones GitHub repo, compiles Go/NestJS/Next.js into immutable container images (`:aa2b9c6`), scans for CVEs with Trivy. |
| **Amazon ECR** | **Registry** | **The Warehouse** | Securely stores versioned, KMS-encrypted, immutable Docker images (`voiceseek/frontend`, `backend`, `dialer`) inside AWS. |
| **ArgoCD** | **CD** *(Continuous Delivery / GitOps)* | **The Delivery Manager** | Watches `deploy/eks/` in Git, deploys the new image tag into EKS, visualizes every resource, detects manual drift (`OutOfSync`), and auto-heals back to Git! |

### Common Gotchas & Interview Takeaways

* **ArgoCD NEVER builds Docker images** — if you ask *"Does ArgoCD replace BuildKit or ECR?"*, the answer is **No**. It only replaces the **`kubectl apply`** deploy step (`Stage 5` in `Jenkinsfile`)!
* **ECR NEVER builds or runs containers** — it only stores images (like a private Docker Hub inside AWS).

---

## Q2: Who is doing the Deploy part right now — Jenkins or ArgoCD?

### Short Summary

**Right now, Jenkins itself does the deploy** (inside **Stage 5: `Deploy to EKS (voiceseek-prod)`** of `Jenkinsfile`, where the `deployer` container runs `kubectl apply`). ArgoCD is installed and running, ready whenever you want to switch from **push-based CI/CD** to **pull-based GitOps**.

---

### Detailed Explanation

#### 1. Small Team / 1 Cluster (Current VoiceSeek Setup)

```text
git push ──► Jenkins (BuildKit → ECR → Trivy → kubectl apply) ──► EKS
```
* Simple, fewer moving parts, **works completely fine** for a single cluster or small team!

#### 2. Growing Team / Multi-Cluster Production (Full GitOps Setup)

```text
git push ──► Jenkins CI (BuildKit → ECR → Trivy → update tag in Git)
                                                       │
EKS Cluster(s) ◄── ArgoCD CD (pulls Git, syncs, detects drift & self-heals!)
```

### Common Gotchas & Interview Takeaways

* **Why enterprises prefer ArgoCD for CD even when using Jenkins/GitHub Actions for CI:**
  1. **Least privilege:** Jenkins never needs cluster-admin / deploy RBAC — only ArgoCD *inside* EKS modifies the cluster.
  2. **Drift protection:** Manual `kubectl edit` or accidental `kubectl delete` is instantly spotted as **`OutOfSync`** and auto-restored.
  3. **Audit & rollback:** One `git revert` cleanly rolls back 1 or 50 clusters identically.
