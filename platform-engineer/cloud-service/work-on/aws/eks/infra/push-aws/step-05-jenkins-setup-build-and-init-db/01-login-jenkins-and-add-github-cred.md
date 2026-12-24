# Step 5 — Mini-Step 5.1: Log In to Jenkins, Secure It & Add `github-voiceseek` Credential

**Folder:** `push-aws/step-05-jenkins-setup-build-and-init-db/`  
**Previous:** [`../step-04-post-apply-kubeconfig-and-secrets/02-verify-eso-secrets-and-optional-telephony.md`](../step-04-post-apply-kubeconfig-and-secrets/02-verify-eso-secrets-and-optional-telephony.md)  
**Next:** [`02-create-job-and-run-buildkit-pipeline.md`](./02-create-job-and-run-buildkit-pipeline.md)

---

## 1. What You Need to Do

1. Print the auto-generated admin password and open Jenkins locally:
   ```bash
   eval "$(terraform -chdir=/mnt/D/acoscale-company/voiceseek/eks-infra output -raw jenkins_admin_password_cmd)"
   kubectl -n jenkins port-forward svc/jenkins 8080:8080
   ```
2. Visit `http://localhost:8080`, sign in as `admin`, and confirm **Manage Jenkins → Security** uses **Jenkins' own user database** (`Allow users to sign up` **unchecked**!) + **Logged-in users can do anything**.
3. Verify **Manage Jenkins → Clouds → `kubernetes`** connects cleanly (`jenkins-agent.jenkins.svc.cluster.local:50000`).
4. Add Global credential ID **`github-voiceseek`** (Username: GitHub username, Password: your fresh fine-grained PAT from `step-01/03`).

---

## 2. Why We Are Doing It

* Locks down Jenkins immediately and lets Jenkins clone private org repo `acoscale/voiceseek` cleanly.

---

## 3. What Will Happen After Doing It

* Jenkins is secured, connected to EKS Kubernetes agents, and authenticated to GitHub.
