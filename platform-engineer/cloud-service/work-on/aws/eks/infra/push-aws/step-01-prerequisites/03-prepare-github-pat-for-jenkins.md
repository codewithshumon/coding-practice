# Step 1 — Mini-Step 1.3: Prepare a Fresh Fine-Grained GitHub PAT for Jenkins

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `$0.00`  
**Previous:** [`02-verify-reusable-acm-certificate.md`](./02-verify-reusable-acm-certificate.md)  
**Next:** [`../step-02-configure-tfvars/01-create-terraform-tfvars.md`](../step-02-configure-tfvars/01-create-terraform-tfvars.md)

---

## 1. What You Need to Do

Because `acoscale/voiceseek` is a **private organization repo**, create a scoped fine-grained PAT in GitHub (**never paste it into chat or commit it to Git!**):
* **GitHub → Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**
* **Resource owner:** `acoscale`
* **Repository access:** Only select repositories → `acoscale/voiceseek`
* **Permissions:** `Contents: Read-only` *(add `Webhooks: Read & write` only if automating webhook creation)*
* **Expiration:** Short (7–30 days for labs)

---

## 2. Why We Are Doing It

* Principle of least privilege: if the token ever leaks, it can only read one repository (`acoscale/voiceseek`) and expires quickly.

---

## 3. What Will Happen After Doing It

* You have the fresh token saved safely in your password manager, ready for Step 5 (`github-voiceseek` credential in Jenkins).
