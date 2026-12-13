# Step 1 — Mini-Step 1.1: Create Terraform `.gitignore` Safety Rules

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target File:** [`../../.gitignore`](../../.gitignore)  
**Cost:** `$0.00`  
**Next:** [`02-write-versions-and-remote-backend.md`](./02-write-versions-and-remote-backend.md)

---

## 1. What You Need to Do

Inside `infra/.gitignore`, block Terraform's local plugin cache, state files, local variable files, crash logs, and override files while keeping `terraform.tfvars.example` tracked:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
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

* **State (`*.tfstate`) contains plaintext secrets:** `terraform.tfstate` saves RDS passwords, connection strings, and resource attributes in plain JSON — committing it once leaks credentials into Git history permanently.
* **Provider Cache (`.terraform/`) is huge (`~600 MB`):** Never bloat Git with compiled Go provider binaries; commit `.terraform.lock.hcl` instead so everyone downloads identical checksums.
* **Negation Order (`!terraform.tfvars.example` after `*.tfvars`):** Allows the safe example template to live in Git while blocking any real `terraform.tfvars`.

---

## 3. What Will Happen After Doing It

* `git status` automatically ignores `.terraform/`, `terraform.tfstate`, `terraform.tfstate.backup`, and `terraform.tfvars`.
* Both `.gitignore` and `terraform.tfvars.example` remain safely tracked in Git.
