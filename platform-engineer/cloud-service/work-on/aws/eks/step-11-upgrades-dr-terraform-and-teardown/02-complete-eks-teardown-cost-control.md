# EKS Step 11 — Mini-Step 11.2: Complete EKS Teardown (`$0.00/hr`)

**Folder:** `eks/step-11-upgrades-dr-terraform-and-teardown/`  
**Cost:** Returns your AWS account back to **`$0.00/hr`**!  
**Previous:** [`01-eks-terraform-blueprint-and-finops.md`](./01-eks-terraform-blueprint-and-finops.md)

---

## 1. Strict Reverse Deletion Order (Avoid Stuck ALBs, EBS & VPCs!)

1. **Delete Kubernetes `Ingress` & `PVC` objects FIRST** (so AWS LBC deletes the ALB/Target Groups and CSI deletes EBS volumes cleanly!):
   ```bash
   kubectl delete ingress --all -n voiceseek-prod
   kubectl delete nodepool,ec2nodeclass --all
   helm uninstall jenkins -n jenkins || true
   kubectl delete pvc --all -A
   ```
2. **Delete Managed Node Group** (`system-ng`) → **Delete EKS Cluster** (`voiceseek-eks-prod`, stops `$0.10/hr` control plane!).
3. **Delete ECR repositories (`--force`)**, **RDS (`voiceseek-eks-db`)**, **ElastiCache (`voiceseek-eks-redis`)**, **Secrets (`--force-delete-without-recovery`)**, **empty & delete S3 buckets**.
4. **Delete VPC Endpoints → NAT Gateway → EIP → Subnets → IGW → Security Groups → `voiceseek-eks-vpc`**.
5. **Schedule KMS Key deletion (`7` days, `$0.00/mo`)** and delete leftover **CloudWatch Log Groups**, **IAM Roles / Pod Identity Associations**, and **local IAM policies (`--scope Local`)**.
6. **Run the Zero-Leftover Verification Sweep** (same 5-section CLI audit from the EC2 track — confirm `0` VPCs, EC2s, EBS volumes, ALBs, NATs, EIPs, RDS, Redis, ECR, EKS clusters!).
