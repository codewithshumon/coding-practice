# Step 1 — Mini-Step 1.4: Prepare the Golden AMI (`golden_ami_id`) Before `alb-asg.tf` Runs

**Folder:** `push-aws/step-01-prerequisites/`  
**Cost:** `~$0.02` one-time during Packer build (`t4g.small` for ~6 min), then `~$0.05/GB/mo` for EBS snapshot (`~$0.20/mo`)  
**Previous:** [`03-check-or-authorize-github-connection.md`](./03-check-or-authorize-github-connection.md)  
**Next:** [`../step-02-configure-tfvars/01-create-terraform-tfvars.md`](../step-02-configure-tfvars/01-create-terraform-tfvars.md)

---

## 1. What You Need to Do

Check if your Golden AMI still exists in `us-east-2`:

```bash
aws ec2 describe-images --owners self --region us-east-2 --query 'Images[*].[ImageId,Name,State]' --output table
```

* **Case A — You see an `available` `voiceseek-prod-base-*` AMI:** Copy its `ami-...` ID!
* **Case B — Empty (you deleted it during Step 10 teardown):**
  Because Packer needs a VPC + Private Subnet + KMS Key + SG + Role to bake the Golden AMI cleanly (and your AWS account is currently empty!), you use a **2-stage bootstrap**:
  1. First, deploy **only VPC + Security + IAM/KMS (`T1`–`T4`)** using Terraform targeted apply:
     ```bash
     cd /mnt/D/acoscale-company/voiceseek/infra
     terraform apply -target=aws_vpc.main -target=aws_nat_gateway.main -target=aws_route_table_association.private_app -target=aws_security_group.tiers -target=aws_kms_key.main -target=aws_iam_instance_profile.ec2
     ```
     *(Or temporarily run `packer build` inside your Default VPC for quick testing using the updated VPC/subnet/KMS IDs in `~/packer-voiceseek/voiceseek-base.pkr.hcl` from [`step-05-golden-ami-packer/03-install-packer-and-create-hcl.md`](../../../ec2/step-05-golden-ami-packer/03-install-packer-and-create-hcl.md) — or in `ec2/infra/push-aws` note that Packer produces a brand-new `ami-...` ID!)*
  2. Copy the newly created `ami-...` ID printed at the end of `packer build`.

---

## 2. Why We Are Doing It

* `alb-asg.tf` configures `aws_launch_template.tiers` with `image_id = var.golden_ami_id`.
* Your Golden AMI has **Node.js 22, Nginx, AWS CLI v2, CloudWatch Agent, and the `voiceseek` Linux user** pre-installed. Without a valid `ami-...` ID, EC2 Launch Templates fail immediately during `terraform apply`.

---

## 3. What Will Happen After Doing It

* You have a valid `available` ARM64 `ami-...` ID in `us-east-2` encrypted with your KMS key (or ready for `t4g.micro` launches).
* All 3 external prerequisites (`acm_certificate_arn`, `github_connection_arn`, `golden_ami_id`) are now ready for **Step 2 (`terraform.tfvars`)**!
