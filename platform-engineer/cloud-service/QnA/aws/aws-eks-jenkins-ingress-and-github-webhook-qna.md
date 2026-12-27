# Amazon EKS Shared-ALB Jenkins Ingress & GitHub Webhook Auto-Builds Q&A

**Services:** Amazon EKS (`v1.37`), Jenkins Controller, AWS Load Balancer Controller (`ALB`), AWS ACM (`*.shumon.site`), GitHub Webhooks, Terraform (`enable_jenkins_ingress`)  
**Topic:** Exposing Jenkins Over HTTPS on the Existing Shared ALB (`$0.00` Extra ALB Cost), Why `success-codes: "200,403"` Is Required, Instant GitHub Webhook Auto-Builds vs Poll SCM, and Production Security Hardening

---

## Q1: What does `enable_jenkins_ingress = true` do (and does it create a second AWS Load Balancer)?

### Short Summary

It creates a Kubernetes **`Ingress` (`jenkins-ingress`)** inside the `jenkins` namespace with **`alb.ingress.kubernetes.io/group.name: voiceseek-shared`**. Because it uses the **exact same `group.name`** and **`*.shumon.site` ACM wildcard certificate** as VoiceSeek's Ingress, AWS Load Balancer Controller attaches **`https://jenkins.shumon.site`** as a new **host routing rule on your existing ALB** — **`$0.00` extra ALB cost!**

---

### Detailed Explanation

#### 1. Shared ALB Routing Table

| Hostname | Route | Kubernetes Service | Extra ALB Cost |
|---|---|---|---|
| `https://voiceseek.shumon.site` | `/api/v1`, `/health`, `/socket.io` | `voiceseek-prod / backend:4000` | `$0.00` (base ALB) |
| `https://voiceseek.shumon.site` | `/` | `voiceseek-prod / frontend:3000` | `$0.00` |
| **`https://jenkins.shumon.site`** | `/` | **`jenkins / jenkins:8080`** | **`$0.00` (same ALB!)** |

#### 2. Why `healthcheck-path: /login` and `success-codes: "200,403"` Matter

When Jenkins security is enabled (**`Allow anonymous read access` unchecked**), the ALB's unauthenticated health probe gets:
* **`/`** → **`403 Forbidden`** (or redirect to `/login`)
* **`/login`** → **`200 OK`** (or `403` depending on plugin/CSRF state)

Setting **`alb.ingress.kubernetes.io/healthcheck-path: /login`** and **`success-codes: "200,403"`** stops the ALB from falsely marking a perfectly healthy Jenkins Pod as `unhealthy` (`Target.ResponseCodeMismatch`) and returning `503 Service Temporarily Unavailable`!

### Common Gotchas & Interview Takeaways

* **Forgetting Namecheap `CNAME`:** Just like `voiceseek`, add a **`CNAME`** record for Host **`jenkins`** pointing to the **exact same ALB DNS name**.
* **Jenkins URL warning in System settings:** After exposing `https://jenkins.shumon.site`, update **Manage Jenkins → System → Jenkins URL** to `https://jenkins.shumon.site/` (still keep `Jenkins URL` inside the **Kubernetes Cloud** config as `http://jenkins.jenkins.svc.cluster.local:8080` so agent pods connect internally!).

---

## Q2: How do instant GitHub Webhook auto-builds work (vs. Poll SCM)?

### Short Summary

Instead of clicking **Build Now** manually or polling GitHub every few minutes, GitHub sends an HTTPS `POST` event directly to **`https://jenkins.shumon.site/github-webhook/`** the moment you run `git push` — triggering Jenkins Build `#N` in **~1–2 seconds**.

---

### Detailed Explanation

#### 1. Webhook vs. Poll SCM vs. Manual

| Trigger Method | Needs Public URL? | Delay After `git push` | Best Use Case |
|---|---|---|---|
| **GitHub Webhook** | **Yes** (`https://jenkins.shumon.site/github-webhook/`) | **~1–2 seconds** | **Real-world production CI/CD** |
| **Poll SCM (`H/5 * * * *`)** | No (stays private!) | 0–5 minutes | Private/internal-only Jenkins |
| **Manual (`Build Now`)** | No | Manual | One-off testing / labs |

#### 2. Exact 2 Places to Configure

1. **Jenkins (`voiceseek-eks → Configure → Triggers`):** Check **`GitHub hook trigger for GITScm polling`** → **Save**.
2. **GitHub (`acoscale/voiceseek → Settings → Webhooks → Add webhook`):**
   * **Payload URL:** `https://jenkins.shumon.site/github-webhook/` *(trailing slash matters!)*
   * **Content type:** `application/json`
   * **Events:** *Just the `push` event*

### Common Gotchas & Interview Takeaways

* **Missing trailing `/` on `/github-webhook/`:** GitHub gets a `302` redirect or `404` and silently fails to trigger builds!
* **Security hardening in real production:** Never leave a public Jenkins login page wide open to the entire internet without protection — restrict `/login` with **`alb.ingress.kubernetes.io/inbound-cidrs`** (your office/VPN IP only!), put **AWS WAF** in front, or allow only GitHub's webhook IP ranges on `/github-webhook/` while keeping the UI behind VPN/SSO!
* **Always keep `Allow users to sign up` and `Allow anonymous read access` UNCHECKED** before flipping `enable_jenkins_ingress = true`!

---

## Q3: What does every single line of the `enable_jenkins_ingress` Terraform command do?

### Short Summary

It flips `enable_jenkins_ingress` from `false` to `true` in `terraform.tfvars`, uses your auto-refreshing `voiceseek-tf` profile, creates **only** `kubernetes_ingress_v1.jenkins[0]` (skipping unrelated GitHub `data.http` refreshes), and verifies the Ingress joined your existing shared ALB.

---

### Detailed Explanation

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
sed -i 's/enable_jenkins_ingress = false/enable_jenkins_ingress = true/' terraform.tfvars
grep enable_jenkins_ingress terraform.tfvars
export AWS_PROFILE=voiceseek-tf
terraform apply -target='kubernetes_ingress_v1.jenkins[0]'
kubectl get ingress -n jenkins
```

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`cd /mnt/D/acoscale-company/voiceseek/eks-infra`** | Moves into the Terraform root folder containing `*.tf` and `terraform.tfvars`. | Terraform reads config and state from the current working directory. |
| **`sed -i 's/enable_jenkins_ingress = false/enable_jenkins_ingress = true/' terraform.tfvars`** | **`-i`** edits the file **in place**; `s/old/new/` replaces `false` with `true`. | Flips the feature flag without opening an editor. |
| **`grep enable_jenkins_ingress terraform.tfvars`** | Prints the updated line back to confirm the replacement actually matched. | Prevents applying unchanged config if spacing differed. |
| **`export AWS_PROFILE=voiceseek-tf`** | Tells Terraform & AWS CLI to use your `credential_process` profile in `~/.aws/config`. | Automatically fetches fresh `aws login` STS tokens — no manual `eval` needed! |
| **`terraform apply -target='kubernetes_ingress_v1.jenkins[0]'`** | Applies **only** the Jenkins `Ingress` resource (`[0]` because it uses `count = ... ? 1 : 0`). | **Why `-target`?** Skipped a local DNS timeout when refreshing `data.http.lbc_iam_policy` from GitHub, finishing in **~5 seconds**! Single quotes stop bash/zsh from interpreting `[0]` as a glob! |
| **`kubectl get ingress -n jenkins`** | Lists the Ingress in the `jenkins` namespace with its `HOSTS` and `ADDRESS`. | Confirms **`jenkins.shumon.site`** received the **exact same ALB DNS** as `voiceseek.shumon.site` (`$0.00` extra ALB!). |

