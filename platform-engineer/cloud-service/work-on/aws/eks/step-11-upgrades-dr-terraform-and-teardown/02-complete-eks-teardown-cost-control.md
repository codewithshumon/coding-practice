# EKS Step 11 — Mini-Step 11.2: Phase 2 — Complete Teardown of Console EKS Stack (`$0.00/hr`)

**Phase:** **2 (Complete Teardown Before Starting Terraform!)** | **Folder:** `eks/step-11-upgrades-dr-terraform-and-teardown/`  
**Cost:** Returns your AWS account back to **`$0.00/hr`**!  
**Previous:** [`01-eks-terraform-blueprint-and-finops.md`](./01-eks-terraform-blueprint-and-finops.md)  
**Next:** [`03-phase-3-terraform-eks-rebuild-roadmap.md`](./03-phase-3-terraform-eks-rebuild-roadmap.md)

---

## 1. Strict Reverse Deletion Order (Avoid Stuck ALBs, EBS & VPCs!)

1. **Delete Kubernetes-Managed AWS Resources FIRST (while EKS & controllers are still alive!):**
   ```bash
   kubectl delete ingress --all -n voiceseek-prod
   kubectl delete ingress --all -n jenkins || true
   kubectl delete nodepool,ec2nodeclass --all
   helm uninstall jenkins -n jenkins || true
   kubectl delete pvc --all -A
   ```
   *(Wait ~60s and confirm zero `voiceseek` ALBs and zero `available`/`in-use` dynamic EBS volumes remain!)*

2. **Delete EKS Managed Node Group & Control Plane (stops `$0.10/hr` immediately!):**
   * Console: **EKS → `voiceseek-eks-prod` → Compute → `system-ng` → Delete** → Wait until gone → **Delete cluster `voiceseek-eks-prod`**.

3. **Delete ECR, Data Tier, Secrets & S3:**
   * Delete all 3 ECR repos (`--force`): `voiceseek/frontend`, `voiceseek/backend`, `voiceseek/dialer`.
   * Delete RDS (`voiceseek-eks-db`), ElastiCache (`voiceseek-eks-redis`), then both Subnet Groups (`voiceseek-eks-db-subnet-group`, `voiceseek-eks-cache-subnet-group`).
   * Force-delete Secrets (`--force-delete-without-recovery`): `voiceseek/eks/{db,redis,jwt,telephony}`.
   * Empty **all versions & delete markers** on `voiceseek-eks-media-043699392309` → Delete bucket.

4. **Delete Networking (`VPC` Dependency Order):**
   * VPC Endpoints (`voiceseek-eks-s3-endpoint` + any Interface Endpoints) → **NAT Gateway (`voiceseek-eks-nat-2a`)** → **Release Elastic IP** → IGW → Route Tables → Security Groups → Subnets → **`voiceseek-eks-vpc`**.

5. **Delete Identity, Keys & Logs:**
   * Schedule deletion on `alias/voiceseek-eks-kms` (`7` days, `$0.00/mo`) and delete alias.
   * Detach policies & delete all `voiceseek-eks-*` / `Karpenter*` IAM roles + any `--scope Local` policies (incl. non-default versions!).
   * Delete runtime CloudWatch Log Groups (`/aws/eks/voiceseek-eks-prod/*`, `/aws/rds/instance/voiceseek-eks-db/*`).
   * *(Keep `$0.00` `voiceseek-monthly-budget`, `shumon.site` ACM cert, and `voiceseek-github-conn` ready for Phase 3 Terraform!)*

6. **Run the 5-Section Zero-Leftover Verification Sweep:** Confirm **0** VPCs, EC2s, EBS volumes, ALBs, NATs, EIPs, RDS, Redis, ECR, and EKS clusters!

---

## 2. Next Phase
Once verified at **`$0.00/hr`**, begin **[`03-phase-3-terraform-eks-rebuild-roadmap.md`](./03-phase-3-terraform-eks-rebuild-roadmap.md)**!
