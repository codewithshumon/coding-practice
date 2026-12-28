# Terraform Workspaces (vs Separate State Directories)

## Short Summary (TL;DR)
* **What it is:** A built-in Terraform feature allowing **multiple isolated state files** (`default`, `dev`, `staging`, `prod`) to share the exact same directory of `.tf` configuration files.
* **How it works:** Run `terraform workspace new dev` / `select prod`; Terraform stores separate state keys (`env:/dev/terraform.tfstate`) and exposes **`terraform.workspace`** inside HCL for naming/sizing.
* **Real-world production use:** Great for **ephemeral PR preview environments** or identical regional clones—**most teams prefer separate folders (`envs/dev`, `envs/prod`) for production isolation**!
* **Cost:** **`$0.00` (Free)**.

---

## 1. Workspaces vs Separate Directories (The Classic Debate)
* **CLI Workspaces:** Easy for identical short-lived envs (`pr-123`), **but dangerous for `prod`**—one wrong `terraform workspace select` runs prod changes from dev vars, and IAM/backend isolation is harder!
* **Separate Folders (`envs/dev/`, `envs/prod/`):** Explicit, separate AWS accounts/state buckets/IAM roles, allows testing new module versions in `dev` *before* touching `prod` (recommended!).

---

## 2. How Does It Work?
1. **Commands:** `terraform workspace list`, `new staging`, `select dev`, `show`, `delete dev`.
2. **Avoid Drift Confusion:** Always check `terraform workspace show` (or display in shell prompt) before running `apply`.

---

## 3. How It Is Used in Real-World Production Apps
* **Best Practice:** Use **separate directories + separate state backends** (or **Terragrunt**) for `dev` / `staging` / `prod`; use **workspaces** only for ephemeral identically-shaped clones.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
