# GitLab CI/CD (Integrated DevSecOps Pipelines)

## Short Summary (TL;DR)
* **What it is:** GitLab's built-in **CI/CD pipeline engine** defined in `.gitlab-ci.yml`, tightly integrated with GitLab repos, container registry, security scanning, and environments.
* **How it works:** Commits and merge requests trigger **pipelines** divided into sequential **stages** (`lint`, `test`, `build`, `deploy`) executed by **GitLab Runners** (shared or self-hosted Kubernetes/Docker executors).
* **Real-world production use:** Full DevSecOps pipelines with merge request approvals, built-in container registry, Terraform state backend, environments, and canary/auto-rollback deploys.
* **Cost:** **Free tier includes 400 compute minutes/month** on GitLab.com; **self-hosted GitLab CE + Runners are `$0.00` (Free)**.

---

## 1. What Is GitLab CI/CD?
GitLab CI/CD provides an all-in-one platform combining source control, CI/CD, registries, and security scanners under a single configuration file (`.gitlab-ci.yml`).

---

## 2. How Does It Work?
1. **Stages & Jobs:** Define `stages:`, parallel jobs per stage, `rules:` for conditional runs, `cache:` for dependencies, and `artifacts:` to pass build outputs between stages.
2. **Runners:** Use Docker or Kubernetes **GitLab Runners** to execute jobs in clean, isolated containers and auto-scale capacity.
3. **Templates & Security:** Reuse shared YAML via `include:` and `extends:`, inject masked/protected CI/CD variables, and enforce protected environments/branches for `prod`.

---

## 3. How It Is Used in Real-World Production Apps
* **Self-Hosted Enterprise DevSecOps:** Teams run GitLab Runners on Kubernetes with autoscaling executors to build, scan, and push to the integrated registry or cloud registries.

---

## 4. What Is the Cost?
* **GitLab CE (self-hosted):** **`$0.00` (Free)** + server/runner compute.
* **GitLab SaaS Free:** 400 compute minutes/month; Premium/Ultimate billed per user/month.
