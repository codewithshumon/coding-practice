# Step 1 — Mini-Step 1.3: Check or Authorize AWS CodeConnections (`voiceseek-github-conn`)

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `$0.00` (first connection + CodePipeline V2 free tier included)  
**Previous:** [`02-check-or-request-acm-certificate.md`](./02-check-or-request-acm-certificate.md)  
**Next:** [`04-prepare-golden-ami-with-packer.md`](./04-prepare-golden-ami-with-packer.md)

---

## 1. What You Need to Do

* **If `aws codeconnections list-connections --region us-east-2` already shows `voiceseek-github-conn` with status `AVAILABLE`:**
  1. Copy its **`ConnectionArn`** — done!
* **If it is missing or `PENDING`:**
  1. Open AWS Console (`us-east-2`) → **Developer Tools → CodePipeline → Settings → Connections** → **Create connection**.
  2. Provider: **`GitHub`** | Connection name: **`voiceseek-github-conn`** → **Connect to GitHub**.
  3. Install / select the **AWS Connector for GitHub** app on your **`acoscale`** organization (`acoscale/voiceseek` repo only) and authorize in browser.
  4. Verify from terminal until `ConnectionStatus` = `AVAILABLE`:
     ```bash
     aws codeconnections list-connections --region us-east-2 --output table
     ```

---

## 2. Why We Are Doing It

* `ci-cd-budget.tf` wires Stage 1 (`Source`) of `voiceseek-prod-pipeline` to `var.github_connection_arn`.
* GitHub App OAuth requires a human browser login & 2FA click — Terraform cannot click OAuth buttons in GitHub, so real production teams authorize CodeConnections once and pass the `AVAILABLE` ARN into Terraform.

---

## 3. What Will Happen After Doing It

* Status turns **`AVAILABLE`**, giving you a permanent `github_connection_arn` (`$0.00`).
* AWS CodePipeline now has read-only webhook/source trigger access strictly to `acoscale/voiceseek`.
