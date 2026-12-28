# HashiCorp Packer (Immutable Golden VM / AMI Builder)

## Short Summary (TL;DR)
* **What it is:** HashiCorp's open-source tool for automating the creation of **immutable, pre-configured machine images** (**AWS AMIs**, Azure Managed Images, GCP Images, VMware, Docker) from a single HCL2 template (`*.pkr.hcl`).
* **How it works:** Packer launches a temporary VM in your VPC, runs **Ansible / Bash provisioners** inside it (installs security patches, `containerd`, CloudWatch/Prometheus agents, applies CIS Linux hardening), shuts it down cleanly, snapshots it into a versioned **Golden AMI**, and deletes the temporary builder VM.
* **Real-world production use:** Auto Scaling Groups (EC2), custom hardened EKS worker nodes, and Bastion/CI Runner VMs boot in **15–30 seconds** with zero runtime `apt-get` failures or configuration drift.
* **Cost:** **Packer CLI is `$0.00` (Free & Open Source)**; you only pay pennies for the temporary builder VM during the 10-minute build + EBS snapshot storage (`~$0.05/GB-mo`) for saved AMIs.

---

## 1. Why Golden Images (Packer + Ansible + Terraform)?
If an EC2 Auto Scaling Group runs `apt-get update` inside `user_data` at boot during a traffic spike, new servers take 5+ minutes to come online—and fail completely if `apt` mirrors blip! **Packer + Ansible** bakes everything ahead of time so **Terraform** launches identical, hardened instances instantaneously.

---

## 2. How Does It Work?
1. **`*.pkr.hcl` Template:** Defines `source "amazon-ebs"` (base Ubuntu/AL2023 AMI) + `provisioner "ansible"` (CIS hardening + agents) + `post-processor "manifest"`.
2. **CI Pipeline:** Runs weekly (or on CVE alerts) in GitHub Actions to build fresh patched AMIs and clean up old AMIs older than 90 days.

---

## 3. What Is the Cost?
* **Packer CLI:** **`$0.00` (Free)** + minimal EBS snapshot storage (`~$0.05/GB-month`).
