# Google Cloud Build

## Short Summary (TL;DR)
* **What it is:** GCP's serverless, container-native **CI/CD pipeline runner** (the GCP equivalent of **AWS CodeBuild / GitHub Actions / Azure Pipelines**).
* **How it works:** GitHub/GitLab pushes trigger `cloudbuild.yaml` steps, where each step runs inside an isolated Docker container (test $\rightarrow$ build $\rightarrow$ scan $\rightarrow$ push to Artifact Registry $\rightarrow$ trigger Cloud Deploy or update GitOps), with optional **Private Pools** inside your VPC.
* **Real-world production use:** Builds and pushes `node-api`, `python-api`, `go-api` images inside GCP without managing Jenkins VMs, runs `terraform plan/apply`, and deploys to GKE/Cloud Run.
* **Cost:** **2,500 free build-minutes/month** (on `e2-medium` default workers, permanent free tier!); after that **`$0.003` per build-minute** (`~$0.18/hour`).

---

## 1. What Is Cloud Build?
**Google Cloud Build** executes builds as a series of containerized steps (`cloudbuild.yaml`) on ephemeral Google-managed or private-VPC worker VMs.

---

## 2. How Does It Work?
1. **Triggers:** Connected to GitHub/GitLab/Bitbucket via PR or branch push (`main`).
2. **Private Pools:** Run builds inside your private VPC so CI can reach private GKE control planes or private SonarQube/Artifact Registry without exposing them publicly.
3. **SLSA Build Provenance:** Automatically generates signed SLSA Level 3 build attestations for supply-chain security.

---

## 3. How It Is Used in Real-World Production Apps
* **Fast GCP-Native CI:** Push to `main` $\rightarrow$ Cloud Build builds Docker image (`sha-<commit>`), pushes to Artifact Registry, and triggers **Cloud Deploy** or commits the new tag to the Argo CD GitOps repo.

---

## 4. What Is the Cost?
* **Free Tier (Always Free):** **2,500 build-minutes/month** on `e2-medium`.
* **After Free Tier:** `$0.003/minute` (`e2-medium`), `$0.016/minute` (`e2-highcpu-8`), `$0.064/minute` (`e2-highcpu-32`).
