# AWS CloudFormation (Native AWS Infrastructure as Code)

## Short Summary (TL;DR)
* **What it is:** AWS's native **Infrastructure as Code (IaC)** service that provisions and manages AWS resources as **stacks** using YAML or JSON templates.
* **How it works:** You declare desired AWS resources in a template; CloudFormation calculates dependencies, creates/updates/deletes them via **Change Sets**, manages state automatically inside AWS, and rolls back on failure.
* **Real-world production use:** AWS-native environments, **StackSets** for multi-account/multi-region landing zones, and the underlying engine behind **AWS CDK** and **AWS SAM**.
* **Cost:** **`$0.00` (Free)** for AWS resources — you only pay for the provisioned AWS resources themselves.

---

## 1. What Is AWS CloudFormation?
CloudFormation is AWS's zero-setup, fully managed IaC engine. Unlike Terraform, you don't need to host or lock a separate state file—AWS tracks stack state and handles automatic rollbacks natively.

---

## 2. How Does It Work?
1. **Templates & Stacks:** YAML/JSON files containing `Parameters`, `Resources`, `Mappings`, `Conditions`, and `Outputs` deployed together as one **Stack**.
2. **Change Sets & Drift Detection:** Preview modifications before applying via **Change Sets** and inspect manual console changes using **Drift Detection**.
3. **CDK & StackSets:** **AWS CDK** synthesizes TypeScript/Python into CloudFormation templates; **StackSets** deploy IAM/guardrails across dozens of AWS accounts in an Organization.

---

## 3. How It Is Used in Real-World Production Apps
* **AWS-Only Teams & Landing Zones:** Ideal for teams standardized 100% on AWS or using AWS CDK/SAM for serverless applications.

---

## 4. What Is the Cost?
* **CloudFormation service:** **`$0.00` (Free)** for standard AWS resource types (custom resource hooks/extensions may incur small charges beyond free tier).
