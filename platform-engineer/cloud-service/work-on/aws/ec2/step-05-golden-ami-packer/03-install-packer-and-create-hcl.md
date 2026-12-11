# Step 5 — Mini-Step 5.3: Install Packer & Session Manager Plugin + Write Golden AMI Config (`voiceseek-base.pkr.hcl`)

## Goal
Install **HashiCorp Packer** + the **AWS SSM Session Manager Plugin** inside **AWS CloudShell** (`us-east-2`), then write your production **`voiceseek-base.pkr.hcl`** template to bake an **ARM64 Ubuntu 24.04 LTS Golden AMI** (Node.js 22, Nginx, CloudWatch Agent, AWS CLI v2, `voiceseek` user/dirs, OS hardening, KMS-encrypted EBS snapshot) inside your private subnet with **zero SSH port `22`**.

---

## Sub-Step 5.3a — Open AWS CloudShell & Install Tools (`$0.00` FREE)

1. Click **`CloudShell`** at the **very bottom-left corner** of your AWS Console (`>_ CloudShell`, verify top-right region inside CloudShell says **Ohio `us-east-2`**).
2. Run this command to install **Packer** into `~/bin` and **AWS Session Manager Plugin**:

```bash
mkdir -p ~/bin ~/packer-voiceseek && cd ~/packer-voiceseek

# 1. Install HashiCorp Packer (static binary into ~/bin)
curl -fsSL https://releases.hashicorp.com/packer/1.11.2/packer_1.11.2_linux_amd64.zip -o /tmp/packer.zip
unzip -o /tmp/packer.zip -d ~/bin && rm /tmp/packer.zip
export PATH="$HOME/bin:$PATH"
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc

# 2. Install AWS Session Manager Plugin (required for ssh_interface = "session_manager")
sudo dnf install -y https://s3.amazonaws.com/session-manager-downloads/plugin/latest/linux_64bit/session-manager-plugin.rpm

# 3. Verify both tools
packer version
session-manager-plugin --version
```

---

## Sub-Step 5.3b — Create `voiceseek-base.pkr.hcl` Inside `~/packer-voiceseek`

Notice every ID below matches your exact AWS infrastructure created in Steps 1–5:
* **VPC:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Subnet:** `subnet-01c81ad9f5f5ce5e1` (`voiceseek-prod-private-app-2a`, NAT Gateway + SSM Endpoints)
* **Security Group:** `sg-05fa5430d66cce900` (`voiceseek-packer-sg`, zero inbound rules!)
* **IAM Instance Profile:** `voiceseek-packer-builder-role` (`AmazonSSMManagedInstanceCore` only)
* **KMS Key:** `arn:aws:kms:us-east-2:043699392309:key/2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9` (`voiceseek-prod-kms`)
* **Runtimes:** **Node.js `22.x`** (matching `backend/Dockerfile` & `frontend/Dockerfile`), **Nginx**, **AWS CLI v2**, **CloudWatch Agent**, `postgresql-client`, `chrony`, `ufw`, `unattended-upgrades`.

```hcl
packer {
  required_plugins {
    amazon = {
      version = ">= 1.3.2"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "region" {
  type    = string
  default = "us-east-2"
}

variable "ami_version" {
  type    = string
  default = "v1"
}

source "amazon-ebs" "voiceseek_ubuntu_arm64" {
  region                      = var.region
  vpc_id                      = "vpc-0fcfda76ad0940eec"
  subnet_id                   = "subnet-01c81ad9f5f5ce5e1" # voiceseek-prod-private-app-2a
  security_group_id           = "sg-05fa5430d66cce900"      # voiceseek-packer-sg (0 inbound)
  iam_instance_profile        = "voiceseek-packer-builder-role"
  associate_public_ip_address = false

  instance_type = "t4g.micro" # ARM64 Graviton Free Tier eligible
  ssh_username  = "ubuntu"
  communicator  = "ssh"
  ssh_interface = "session_manager"

  ami_name        = "voiceseek-prod-base-${var.ami_version}-{{timestamp}}"
  ami_description = "VoiceSeek Production Immutable Base AMI (Ubuntu 24.04 ARM64, Node 22, Nginx, CW Agent)"
  encrypt_boot    = true
  kms_key_id      = "arn:aws:kms:us-east-2:043699392309:key/2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Enforce IMDSv2
    http_put_response_hop_limit = 1
  }

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"] # Canonical
  }

  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name        = "voiceseek-prod-base"
    Environment = "prod"
    Project     = "voiceseek"
    Tier        = "golden-ami"
    OS          = "ubuntu-24.04-arm64"
  }
}

build {
  name    = "voiceseek-golden-ami"
  sources = ["source.amazon-ebs.voiceseek_ubuntu_arm64"]

  provisioner "shell" {
    inline_shebang = "/bin/bash -e"
    inline = [
      "set -euo pipefail",
      "export DEBIAN_FRONTEND=noninteractive",

      "# 1. Wait for cloud-init & update base OS",
      "cloud-init status --wait || true",
      "sudo apt-get update -y",
      "sudo apt-get upgrade -y",
      "sudo apt-get install -y curl wget gnupg ca-certificates jq unzip acl chrony ufw fail2ban unattended-upgrades postgresql-client",

      "# 2. Install Node.js 22 LTS (matching VoiceSeek backend/frontend Dockerfiles)",
      "curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -",
      "sudo apt-get install -y nodejs",
      "node -v && npm -v",

      "# 3. Install Nginx (enabled; default site disabled cleanly)",
      "sudo apt-get install -y nginx",
      "sudo rm -f /etc/nginx/sites-enabled/default",
      "sudo systemctl enable nginx",

      "# 4. Install AWS CLI v2 (ARM64)",
      "curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip -o /tmp/awscliv2.zip",
      "unzip -q /tmp/awscliv2.zip -d /tmp && sudo /tmp/aws/install",
      "rm -rf /tmp/aws /tmp/awscliv2.zip",
      "aws --version",

      "# 5. Install Amazon CloudWatch Agent (ARM64)",
      "curl -fsSL https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/arm64/latest/amazon-cloudwatch-agent.deb -o /tmp/cwagent.deb",
      "sudo dpkg -i /tmp/cwagent.deb && rm -f /tmp/cwagent.deb",

      "# 6. Create non-login voiceseek runtime user & FHS directories",
      "sudo useradd --system --home /opt/voiceseek --shell /usr/sbin/nologin voiceseek || true",
      "sudo mkdir -p /opt/voiceseek/frontend /opt/voiceseek/backend /opt/voiceseek/dialer /var/log/voiceseek",
      "sudo chown -R voiceseek:voiceseek /opt/voiceseek /var/log/voiceseek",

      "# 7. Ensure /run/voiceseek exists on tmpfs (RAM-only runtime secrets) on every boot",
      "echo 'd /run/voiceseek 0750 voiceseek voiceseek -' | sudo tee /etc/tmpfiles.d/voiceseek.conf",

      "# 8. Kernel network & file-descriptor tuning for high-concurrency Node/Go",
      "printf 'net.core.somaxconn = 4096\\nnet.ipv4.tcp_tw_reuse = 1\\nfs.file-max = 2097152\\n' | sudo tee /etc/sysctl.d/99-voiceseek.conf >/dev/null",
      "sudo sysctl --system",

      "# 9. Clean package caches & temporary logs before AMI snapshot",
      "sudo apt-get autoremove -y && sudo apt-get clean",
      "sudo rm -rf /var/lib/apt/lists/* /tmp/* ~/.bash_history"
    ]
  }
}
```

---

## Sub-Step 5.3c — Initialize, Validate & Build (`packer build`)
1. `packer init voiceseek-base.pkr.hcl`
2. `packer validate voiceseek-base.pkr.hcl`
3. `packer build voiceseek-base.pkr.hcl` *(takes ~4–6 minutes; automatically creates the AMI and terminates the temporary `t4g.micro` EC2 builder when finished!)*
