# EKS Step 1 — Mini-Step 1.3: VPC Endpoints (`S3`, `ECR`, `STS`, `SSM`, `Logs`) & Flow Logs

**Folder:** `eks/step-01-eks-vpc-and-subnets/`  
**Cost:** S3 Gateway = **`$0.00`** | Interface Endpoints = **`~$0.01/hr` each** *(optional lab cost optimization: start with **S3 Gateway `$0.00` + rely on NAT GW** for lab testing, OR create full PrivateLink endpoints for enterprise production!)*  
**Previous:** [`02-subnet-tags-and-nat-gateway.md`](./02-subnet-tags-and-nat-gateway.md)  
**Next:** [`../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md`](../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md)

---

## 1. Quick Reference Table

| Endpoint Service | Type | Why EKS Needs It | Cost |
|---|---|---|---|
| **`com.amazonaws.us-east-2.s3`** | **Gateway** (attach to `private-app-rt`) | **FREE!** ECR container image **layers** live in S3 — saves huge NAT GW GB charges! | **`$0.00`** |
| `ecr.api` & `ecr.dkr` | Interface (`private-app` subnets, Private DNS `ON`) | Pull container images from ECR without hitting the internet | `~$0.02/hr` total |
| `sts`, `secretsmanager`, `ssm`, `ssmmessages`, `ec2messages`, `logs` | Interface | Pod Identity/IRSA token calls, ESO secrets, SSM node debugging, CW logs | `~$0.01/hr` each |

*(**Lab Tip:** ALWAYS create the **`$0.00` S3 Gateway Endpoint**. Skip the paid Interface Endpoints during short learning labs unless you specifically want zero-NAT air-gapped testing — your NAT GW handles those calls cheaply at tiny lab volume!)*

---

## 2. Security Group for Interface Endpoints (If Created)
* Name: `voiceseek-eks-vpce-sg`
* Inbound: **`TCP 443`** from **`10.10.0.0/16`** (`voiceseek-eks-vpc`).
* VPC Flow Logs (optional in lab, mandatory in prod): Parquet hourly logs → SSE-S3 bucket with 30-day lifecycle expiry.

---

## 3. Verification & Next Step
Confirm `voiceseek-eks-s3-vpce` is **Available** on `voiceseek-eks-private-app-rt`, then move to **[`../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md`](../step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md)**.
