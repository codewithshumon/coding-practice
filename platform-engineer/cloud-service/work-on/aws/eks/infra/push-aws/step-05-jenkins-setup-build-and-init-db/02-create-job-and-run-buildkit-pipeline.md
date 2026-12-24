# Step 5 — Mini-Step 5.2: Create `voiceseek-eks` Job & Run Rootless BuildKit Pipeline

**Folder:** `push-aws/step-05-jenkins-setup-build-and-init-db/`  
**Previous:** [`01-login-jenkins-and-add-github-cred.md`](./01-login-jenkins-and-add-github-cred.md)  
**Next:** [`03-run-prisma-db-push.md`](./03-run-prisma-db-push.md)

---

## 1. What You Need to Do

1. **Before running Build `#1`:** Make sure `deploy/eks/01-workloads.yaml` mounts `rds-ca-bundle` + `NODE_EXTRA_CA_CERTS` (and `Jenkinsfile` wraps `aws ecr get-login-password` with `set +x`).
2. Create a new **Pipeline** job named **`voiceseek-eks`**:
   * **Definition:** `Pipeline script from SCM` → `Git`
   * **Repo URL:** `https://github.com/acoscale/voiceseek.git`
   * **Credentials:** `github-voiceseek`
   * **Branch:** `*/main` · **Script Path:** `Jenkinsfile`
3. Click **Build Now**!
   *(Optional instant auto-builds: set `enable_jenkins_ingress = true` in `terraform.tfvars`, run `terraform apply`, check **GitHub hook trigger for GITScm polling**, and add `https://jenkins.shumon.site/github-webhook/` in GitHub.)*

---

## 2. Why We Are Doing It

* Rootless BuildKit (`moby/buildkit:rootless`) builds and pushes `dialer`, `backend`, and `frontend` with immutable Git SHA tags, Trivy scans them, and `deployer` rolls them out using `jenkins-voiceseek-deployer` (which now includes `serviceaccounts`!).

---

## 3. What Will Happen After Doing It

* All 5 Jenkins stages turn **GREEN** (`Checkout` → `ECR Login` → `BuildKit` → `Trivy` → `Deploy to EKS`) and the shared HTTPS ALB is created automatically!
