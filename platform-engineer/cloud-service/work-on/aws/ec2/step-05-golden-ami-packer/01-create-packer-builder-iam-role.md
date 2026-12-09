# Step 5 — Mini-Step 5.1: Create Packer Builder IAM Role (`voiceseek-packer-builder-role`, `$0.00` FREE)

## Why Step 5 (`Golden AMI Pipeline with HashiCorp Packer`) Comes Next
In real-world **Traditional EC2 (no Docker)** production, you **never** SSH into live Auto Scaling servers to run `apt install nodejs`, `npm install`, or `go build`. Instead, you bake **Immutable Golden AMIs** ahead of time using **HashiCorp Packer**:
* Every EC2 instance booted by your Launch Template & Auto Scaling Group already has Ubuntu 24.04 hardened, Node.js 20, Go, Nginx, CloudWatch Agent, and AWS SSM Agent baked in (`<60s` boot-to-healthy!).
* Even during the AMI bake itself, senior DevOps teams **never open Port `22` (`SSH`) to the internet** — Packer connects to a temporary private EC2 builder inside **`voiceseek-prod-private-app-2a`** over **AWS Systems Manager (`SSM Session Manager`)**, which requires an **IAM Role** on that temporary builder instance.

---

## Where to Go in the AWS Console
1. Press `Alt+S` → type **`IAM`** → open **IAM**.
2. In the left sidebar under **Access management**, click **`Roles`**.
3. Click **`Create role`**.
4. **Region Note:** IAM is global, and your account remains in **Ohio (`us-east-2`)**.

---

## Exact Console Field Configuration

### Step 1 — Select trusted entity

| Field Name | Exact Value to Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Trusted entity type** | **`AWS service`** | Allows temporary EC2 builder instances launched by Packer to assume this role via IMDSv2. |
| **Service or use case** | **`EC2`** *(radio button: `EC2 — Allows EC2 instances to call AWS services on your behalf`)* | Standard EC2 instance-profile trust policy (`sts:AssumeRole` for `ec2.amazonaws.com`). |

Click **`Next`**.

---

### Step 2 — Add permissions

Search and check **ONLY this 1 AWS Managed Policy**:

| Policy Name | Purpose |
|---|---|
| **`AmazonSSMManagedInstanceCore`** | Allows Packer's temporary builder EC2 instance (with **zero public IP & zero open port 22**) to register with SSM and let Packer run provisioning commands securely over **`ssh_interface = "session_manager"`** via your Step 1 Interface Endpoints (`ssm`, `ssmmessages`, `ec2messages`)! |

> [!IMPORTANT]
> **Least Privilege Check:** Do **NOT** attach `SecretsManagerReadWrite`, `AdministratorAccess`, or your S3 media bucket permissions to `voiceseek-packer-builder-role`! Golden AMI builders should never have access to production runtime secrets or customer data.

Click **`Next`**.

---

### Step 3 — Name, review, and create

| Field Name | Exact Value to Enter | Why We Use This Value & Important Notes |
|---|---|---|
| **Role name** | `voiceseek-packer-builder-role` | Clear, least-privilege role dedicated strictly to Packer AMI builds (and creating an EC2 role in AWS Console automatically creates a matching **Instance Profile** named `voiceseek-packer-builder-role`!). |
| **Description** | `Least-privilege IAM role for HashiCorp Packer temporary EC2 builder via SSM Session Manager (zero SSH)` | Audit clarity. |
| **Tags** *(4 FinOps Tags)* | `Name` = `voiceseek-packer-builder-role`<br>`Environment` = `prod`<br>`Project` = `voiceseek`<br>`Tier` = `cicd` | Matches VoiceSeek's standard FinOps tagging convention (`Tier = cicd` for build/pipeline tooling). |

Click **`Create role`**.

---

## Verification & Immediate Next Step
1. Open **`voiceseek-packer-builder-role`** → verify **Permissions policies (1)** = **`AmazonSSMManagedInstanceCore`** and **Trust relationships** allows **`ec2.amazonaws.com`**.
2. Send a screenshot of the created **`voiceseek-packer-builder-role`** summary — next (**Mini-Step `5.2`**) we create the outbound-only Security Group **`voiceseek-packer-sg`** (zero inbound rules!) before running Packer!
