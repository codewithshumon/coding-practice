---
description: Project-level rules and persistent memory for AWS EC2, EKS, and Fargate step-by-step production learning and runbook documentation.
---

# AWS Step-by-Step Production Practice Rules & Memory

## 1. Core Execution Rules (Always Active)

1. **Strictly One Mini-Step at a Time:**
   - Walk the user through **only one mini-step / console screen / command at a time**.
   - Stop after each mini-step and wait for the user's screenshot or confirmation before moving to the next one.

2. **Create a Step Folder & Detailed Field Guide for EVERY Step & Sub-Step:**
   - Base AWS practice directory: `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/` (`ec2/`, `eks/`, `fargate/`).
   - Every time the user works on a step or sub-step in `ec2/`, `eks/`, or `fargate/`:
     1. Create (or reuse) a **step folder** inside the active category folder (e.g., `ec2/step-01-multi-az-vpc/`, `ec2/step-02-security-groups-waf/`, `eks/step-01-eks-vpc/`).
     2. Inside that folder, create a numbered Markdown file for the current sub-step/screen (e.g., `01-create-base-vpc.md`, `02-enable-dns-hostnames.md`).
     3. Document **every single field/setting** on that screen/config (no skipping!) with:
        - **Quick Reference Table** (Field #, Exact Console/Config Field Name, Value to Put, Cost Impact, Mutability).
        - For **each field**, explicitly provide:
          1. **Exact Field Name** (matching AWS Console / CLI / Terraform / YAML verbatim)
          2. **Exact Value to Put**
          3. **Why We Put That Value** (architectural & production reasoning)
          4. **Everything You Need to Know About This Field** (AWS limits, hidden charges, immutability/gotchas, enterprise alternatives, and interview takeaways)
        - **Verification & Immediate Next Step** section at the bottom.

3. **Real-World Production Depth (Job Preparation Mode):**
   - Never skip or water down real-world production tools/practices even if the VoiceSeek app doesn't strictly require them. Explain and document everything used in real-world production for that category.

4. **Always Include a Short Summary in Chat:**
   - Every time you create or update a step/sub-step guide file, **always include a concise summary directly in your chat response** covering what each field does, why that value is chosen, and the key production/interview gotchas—alongside the exact action for the current mini-step.

---

## 2. Project Memory & Current Progress

* **Application Context:** VoiceSeek (`acoscale/voiceseek`) — Go Dialer (`:8080`), NestJS API + Socket.IO (`:4000`), Next.js Frontend + BFF (`:3000`), PostgreSQL, Valkey/Redis.
* **AWS Environment:** Region `us-east-2` (Ohio), Account ID `043699392309`, Target Domain `voiceseek.shumon.site`.
* **Learning Tracks & Order:**
  1. **ECS Fargate (`COMPLETED`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/fargate/voiceseek-complete-aws-devops-runbook.md`
  2. **Traditional EC2 Without Docker (`CURRENT — Active`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/voiceseek-ec2-complete-runbook.md`
  3. **Amazon EKS (`NEXT`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/eks/voiceseek-eks-complete-runbook.md`
* **Current Position in EC2 Track:**
  * **Step:** `Step 1: Multi-AZ 3-Tier VPC, NAT Gateways & VPC Endpoints` (`ec2/step-01-multi-az-vpc/`)
  * **Created Resources:** `voiceseek-prod-vpc` (`vpc-0fcfda76ad0940eec`, `10.0.0.0/16`, DNS resolution & DNS hostnames `Enabled`)
  * **Completed Sub-Step Files:**
    * `ec2/step-01-multi-az-vpc/01-create-base-vpc.md`
    * `ec2/step-01-multi-az-vpc/02-enable-vpc-dns-settings.md`
    * `ec2/step-01-multi-az-vpc/03-create-public-subnets.md`
  * **Pending Action:** User is creating the 3 Public Subnets (`voiceseek-prod-public-2a`, `2b`, `2c`); next mini-step is creating the 3 **Private App Subnets** (`1.1d`).
