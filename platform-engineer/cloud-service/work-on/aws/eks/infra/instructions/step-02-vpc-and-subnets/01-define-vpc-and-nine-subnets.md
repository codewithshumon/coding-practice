# Step 2 — Mini-Step 2.1: Define `10.10.0.0/16` VPC & 9 Tagged Subnets

**Folder:** `instructions/step-02-vpc-and-subnets/`  
**Target File:** `../../vpc.tf`  
**Cost:** `$0.00`  
**Previous:** [`../step-01-scaffold-providers-and-variables/04-define-variables-and-tfvars-example.md`](../step-01-scaffold-providers-and-variables/04-define-variables-and-tfvars-example.md)  
**Next:** [`02-create-igw-nat-and-route-tables.md`](./02-create-igw-nat-and-route-tables.md)

---

## 1. What You Need to Do

Create `aws_vpc.this` (`10.10.0.0/16`, DNS hostnames & support ON) and **9 subnets across 3 AZs** using `for_each`:
* **3 Public subnets** (`/24`): tagged `kubernetes.io/role/elb = "1"` and `kubernetes.io/cluster/${var.cluster_name} = "shared"`
* **3 Private App subnets** (`/19` — large enough for VPC CNI prefix delegation!): tagged `kubernetes.io/role/internal-elb = "1"`, `kubernetes.io/cluster/${var.cluster_name} = "shared"`, and `karpenter.sh/discovery = var.cluster_name`
* **3 Isolated Data subnets** (`/24`): no EKS/ELB/Karpenter tags (RDS & Valkey only!)

---

## 2. Why We Are Doing It

* **`/19` private subnets (~8,190 IPs each):** EKS VPC CNI assigns real VPC IPs directly to Pods (prefix delegation allocates `/28` = 16 IPs per slot). `/24` fills up quickly under scaling!
* **Mandatory discovery tags:** Without `kubernetes.io/role/elb = "1"`, AWS Load Balancer Controller refuses to create internet-facing ALBs; without `karpenter.sh/discovery`, Karpenter finds zero subnets for new EC2 nodes.

---

## 3. What Will Happen After Doing It

* `vpc.tf` exports clean subnet maps for `eks-cluster.tf` (private-app only!), `storage-data.tf` (isolated data only!), and Karpenter's `EC2NodeClass` selector.
