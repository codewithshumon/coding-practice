# Step 1 — Mini-Step 1.1: Create Terraform `.gitignore` Safety Rules

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target File:** [`../../.gitignore`](../../.gitignore)  
**Cost:** `$0.00`  
**Next:** [`02-write-versions-and-remote-backend.md`](./02-write-versions-and-remote-backend.md)

---

## 1. What You Need to Do

Inside `eks-infra/.gitignore`, block Terraform's local plugin cache, state files, binary plan files, local variable files, crash logs, and override files while keeping `terraform.tfvars.example` and `.terraform.lock.hcl` tracked:

```gitignore
# Terraform state & sensitive files (NEVER commit these!)
.terraform/
*.tfstate
*.tfstate.*
*.tfplan
*.tfvars
*.tfvars.json
!terraform.tfvars.example
crash.log
crash.*.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json
```

---

## 2. Why We Are Doing It

* **State (`*.tfstate`) & Plan (`*.tfplan`) contain plaintext secrets:** RDS passwords, Secrets Manager strings, and TLS keys live inside state/plan files — committing them once leaks credentials permanently in Git history.
* **Provider Cache (`.terraform/`) is huge (`~600+ MB`):** Never bloat Git with downloaded Go provider binaries; commit `.terraform.lock.hcl` instead so every machine downloads identical checksums.
* **Negation Order (`!terraform.tfvars.example` after `*.tfvars`):** Allows the safe example template to live in Git while blocking any real `terraform.tfvars`.

---

## 3. What Will Happen After Doing It

* `git status` automatically ignores `.terraform/`, `*.tfstate*`, `*.tfplan`, and `terraform.tfvars`.
* Both `.gitignore`, `terraform.tfvars.example`, and `.terraform.lock.hcl` remain safely tracked in Git.
