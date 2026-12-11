# Step 5 — Mini-Step 5.2: Create Packer Builder Security Group (`voiceseek-packer-sg`, `$0.00` FREE)

## Goal
Create a dedicated, **zero-inbound** Security Group **`voiceseek-packer-sg`** inside `voiceseek-prod-vpc` (`vpc-0fcfda76ad0940eec`) for Packer's temporary AMI build instance so **port `22` (`SSH`) is completely closed** even while building your Golden AMI.

---

## Where to Go in the AWS Console
1. Press `Alt+S` → type **`Security groups`** → open **Security groups (VPC)**.
2. Verify top-right region is **Ohio (`us-east-2`)**.
3. Click **`Create security group`**.

---

## Quick Reference Table

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Security group name** | `voiceseek-packer-sg` | **`$0.00` FREE** | Immutable |
| 2 | **Description** | `Outbound-only SG for HashiCorp Packer temporary AMI builder (SSM Session Manager, zero SSH)` | Free | Immutable |
| 3 | **VPC** | Click **`×`** to remove Default VPC, then select **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) | Free | Immutable |
| 4 | **Inbound rules** | **NONE (leave completely empty!)** | Free | Mutable |
| 5 | **Outbound rules** | Keep default: **`All traffic`** / `All` / `0.0.0.0/0` | Free | Mutable |
| 6 | **Tags** *(4 FinOps Tags)* | `Name` = `voiceseek-packer-sg`<br>`Environment` = `prod`<br>`Project` = `voiceseek`<br>`Tier` = `cicd` | Free | Mutable |

---

## Why Leave Inbound Rules Completely Empty?
* **How Packer connects without port `22`:** With `ssh_interface = "session_manager"` (SSM Session Manager), the EC2 instance initiates an **outbound HTTPS (`443`) WebSocket** through **`voiceseek-prod-ssmmessages-vpce`** (`vpce-095cdde06176f0795`, whose `voiceseek-vpce-sg` allows `443` from `10.0.0.0/16`). Nothing in AWS ever opens an inbound TCP port to the builder!
* **How the builder downloads Ubuntu packages (`apt`, Node.js 20, Go, Nginx, CloudWatch Agent):** Outbound traffic in `voiceseek-prod-private-app-2a` goes through **`voiceseek-prod-nat-2a`** (`nat-0e79c3e623fe6e538`), and stateful Security Groups automatically allow the return response packets without any inbound rule.

---

## Verification & Immediate Next Step
1. Confirm `VPC ID = vpc-0fcfda76ad0940eec`, **Inbound rules (0)**, and **Outbound rules (1 — All traffic)**, then click **`Create security group`**.
2. Send a screenshot of **`voiceseek-packer-sg`** created (showing its `sg-...` ID!) — next (**Mini-Step `5.3`**) we check/install **HashiCorp Packer** and write & build your real production **VoiceSeek Golden AMI**!
