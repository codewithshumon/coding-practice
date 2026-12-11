# Step 6 — Mini-Step 6.3a: Connect GitHub (`acoscale/voiceseek`) via AWS CodeConnections (`$0.00` FREE)

## Goal
Create a secure, OAuth-authenticated **AWS CodeConnection** to your GitHub account (`acoscale/voiceseek`) inside **`us-east-2`** so **AWS CodePipeline + AWS CodeBuild** automatically trigger on every `git push`, compile native ARM64 bundles (`dialer`, `backend`, `frontend`), and upload them straight to **`s3://voiceseek-prod-deploy-artifacts-043699392309`** without any manual laptop uploads!

---

## Where to Go in the AWS Console
1. Press **`Alt+S`** → type **`CodePipeline`** → open **CodePipeline** (Developer Tools).
2. Verify top-right region is **Ohio (`us-east-2`)**.
3. In the left sidebar, expand **`Settings`** (at the bottom of the Developer Tools menu) → click **`Connections`**.
4. Click the orange **`Create connection`** button.

---

## Exact Console Field Configuration

| Wizard Step | Exact Console Field Name | Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|---|
| **Select a provider** | **Provider** | **`GitHub`** | Connects CodePipeline to `github.com/acoscale/voiceseek` via the official AWS Connector for GitHub App (replaces deprecated OAuth v1 webhooks). |
| **Connection settings** | **Connection name** | `voiceseek-github-conn` | Clear connection name in `us-east-2` (`$0.00` FREE). |

Click **`Connect to GitHub`**!

---

## Authorize & Install the AWS Connector for GitHub App
1. On the next screen (**Connect to GitHub**), click **`Install a new app`** *(unless you already see your `acoscale` GitHub App installation in the dropdown)*.
2. GitHub opens a popup asking where to install **AWS Connector for GitHub**:
   - Select your **`acoscale`** account / org.
   - Choose **`Only select repositories`** → select **`voiceseek`** *(least privilege!)* → click **`Install & Authorize`**.
3. Back in AWS Console, verify **GitHub Apps** shows your installation ID, then click **`Connect`**.

---

## Verification & Immediate Next Step
1. Verify **`voiceseek-github-conn`** status turns green **`Available`**.
2. Send a screenshot of **`Connections`** showing **`voiceseek-github-conn` (`Available`)** — next (**Mini-Step `6.3b`**) we prepare `buildspec.yml` + push `deploy/ec2/` cleanly to GitHub, then build your **AWS CodeBuild** project (`6.3c`) and **AWS CodePipeline** (`6.3d`)!
