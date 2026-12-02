# Step 6: CI/CD with GitHub Actions + Jenkins + BuildKit + Trivy + GitOps

This step covers **both** enterprise CI engines feeding into your **Argo CD GitOps** loop:
- **Part A (this file):** **GitHub Actions** (Self-Hosted Runner) -> BuildKit -> Trivy -> GitOps auto-deploy
- **Part B ([JENKINS_README.md](JENKINS_README.md)):** **Jenkins in Kubernetes (`kind`)** -> Dynamic K8s Agent Pod (`Jenkinsfile` at repo root) -> Rootless BuildKit -> Trivy

---

## 1. Install Trivy (Container Security Scanner)
```bash
sudo apt-get update && sudo apt-get install -y wget apt-transport-https gnupg
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee /etc/apt/sources.list.d/trivy.list
sudo apt-get update && sudo apt-get install -y trivy
trivy --version
```

---

## 2. Register a GitHub Self-Hosted Runner on Kali
*(Why self-hosted? So the runner can push directly to your `localhost:5001` OCI registry, just like private runners inside an AWS/Azure/GCP VPC push to private registries.)*

1. Open your GitHub repo: **`https://github.com/codewithshumon/coding-practice/settings/actions/runners/new`**
2. Select **Linux** -> **x64**.
3. Copy and run the **Download** and **Configure** commands in a separate folder (e.g., `mkdir -p ~/actions-runner && cd ~/actions-runner`), then start it:
   ```bash
   ./run.sh
   ```
   *(Keep this terminal running while testing CI/CD.)*

---

## 3. Push the Workflow File to GitHub
```bash
cd /home/shumon/Documents/coding-practice
git add .github/workflows/polyglot-cicd.yml practical/
git commit -m "feat: add GitHub Actions + BuildKit + Trivy + GitOps pipeline"
git push origin HEAD
```

---

## 4. Trigger & Watch the Full End-to-End Pipeline
1. Go to **`https://github.com/codewithshumon/coding-practice/actions`** -> click **Polyglot CI/CD (BuildKit + Trivy + GitOps)** -> **Run workflow**.
2. Watch the 3 jobs run on your local Kali runner:
   - `lint-and-test`
   - `build-scan-push` (BuildKit tags `sha-<commit>`, scans with Trivy, pushes to `localhost:5001`)
   - `update-gitops` (updates `values.yaml` with the new `sha-...` tag and pushes `[skip ci]`)
3. Check Argo CD (`https://localhost:8081` or `kubectl get pods -n staging -w`)—Argo CD automatically detects the new Git commit and rolls out the new `sha-...` image!

---

## Next
Tell me **"done"** once your pipeline runs end-to-end and Argo CD rolls out the new `sha-...` tag, and we'll move to **Step 7: Terraform + Cloud (AWS via LocalStack)**.
