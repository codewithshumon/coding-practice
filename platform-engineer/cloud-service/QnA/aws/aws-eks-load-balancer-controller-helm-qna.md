# Amazon EKS AWS Load Balancer Controller (Helm Install) Q&A

**Services:** Amazon EKS (`v1.37`), AWS Load Balancer Controller (`LBC`), Helm (`v3`), Application Load Balancer (`ALB`), EKS Pod Identity, Kubernetes `IngressClass`  
**Topic:** Part-by-Part Breakdown of `helm repo add / update`, `helm upgrade --install aws-load-balancer-controller` (Every Flag Explained), Passwordless Auth via EKS Pod Identity, Verifying Deployment & `IngressClass`, and Shared ALB Cost Optimization in Real-World Production

---

## Q1: What do `helm repo add eks https://aws.github.io/eks-charts` and `helm repo update` do (and how is this different from Karpenter's `oci://...` install)?

### Short Summary

**`helm repo add`** registers AWS's official Helm chart catalog under the local nickname **`eks`**, and **`helm repo update`** downloads the latest chart index (versions + URLs) to your laptop. Unlike **Karpenter** (which used a modern **OCI registry** `oci://public.ecr.aws/karpenter/karpenter` requiring no `repo add`), the **AWS Load Balancer Controller** is still published as a classic **HTTPS Helm repository**.

---

### Detailed Explanation

#### 1. Easy Mental Model: App Store Catalog vs. Direct App Download

* **`helm repo add eks https://aws.github.io/eks-charts`:** Adds AWS's official EKS chart store to your laptop's Helm client (like adding an apt/brew tap — **`$0.00`**, touches nothing in AWS!).
* **`helm repo update`:** Refreshes the catalog list so Helm knows the newest chart versions compatible with your cluster (`kubectl` / EKS `1.37`).

#### 2. Classic Helm Repo vs. OCI Registry

| Style | Example from Our EKS Lab | Needs `helm repo add`? |
|---|---|---|
| **Classic Helm Repo (`https://`)** | `eks/aws-load-balancer-controller` (`https://aws.github.io/eks-charts`) | **Yes** (`helm repo add` + `update`) |
| **OCI Registry (`oci://`)** | `oci://public.ecr.aws/karpenter/karpenter` | **No** (pulls directly like a Docker image!) |

### Common Gotchas & Interview Takeaways

* **Forgetting `helm repo update`:** Installing later on the same laptop without `helm repo update` silently installs an outdated chart cached locally months earlier.
* **No internet needed on EKS nodes to run `helm`:** `helm` runs on your laptop, renders Kubernetes YAML locally, and sends it to the EKS API server — only the worker nodes pull the actual container image from AWS ECR.

---

## Q2: What does every single line and flag of `helm upgrade --install aws-load-balancer-controller ...` do?

### Short Summary

**`helm upgrade --install`** is the **idempotent** deploy command (installs if missing, upgrades cleanly if already installed). Each `--set` flag passes exact cluster context (`clusterName`, `region`, `vpcId`, `serviceAccount`, `replicaCount`) so the controller can talk to AWS EC2/ELB APIs accurately inside your private VPC.

---

### Detailed Explanation

#### Line-by-Line Breakdown Table

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`helm upgrade --install`** | If release doesn't exist → install it. If it already exists → upgrade it in place. | **Idempotent** — safe to re-run in scripts and CI/CD pipelines without `"already exists"` errors! |
| **`aws-load-balancer-controller`** | The **Helm release name** (your label for this installation inside the namespace). | Lets you run `helm list -n kube-system`, `helm upgrade`, or `helm uninstall`. |
| **`eks/aws-load-balancer-controller`** | `<repo-nickname>/<chart-name>` to install. | Points to AWS's official LBC chart from `https://aws.github.io/eks-charts`. |
| **`-n kube-system`** | Target Kubernetes namespace. | Standard home for cluster-wide system controllers (CoreDNS, kube-proxy, VPC CNI, LBC). |
| **`--set clusterName=voiceseek-eks-prod`** | Tells LBC which EKS cluster it owns. | LBC tags ALBs/Target Groups with `elbv2.k8s.aws/cluster: voiceseek-eks-prod` and discovers subnets matching `kubernetes.io/cluster/voiceseek-eks-prod`. |
| **`--set serviceAccount.create=true`** | Tells Helm to create the Kubernetes `ServiceAccount` object. | Our **EKS Pod Identity Association** binds to `(kube-system, aws-load-balancer-controller)` — this creates the matching K8s account for the Pod to run as! |
| **`--set serviceAccount.name=aws-load-balancer-controller`** | Exact name of that `ServiceAccount`. | **Must match character-for-character** the `serviceAccount` name registered in `aws eks create-pod-identity-association`! |
| **`--set region=us-east-2`** | Hardcodes the AWS Region for ELB/EC2/WAF API calls. | Prevents startup failures when IMDSv2 hop limit = `1` blocks Pods from auto-discovering the region via EC2 metadata! |
| **`--set vpcId=vpc-04a6669e18828b97f`** | Hardcodes our EKS VPC ID. | Same IMDSv2 reason: lets LBC create Target Groups & ALBs strictly inside `voiceseek-eks-vpc` even when Pods cannot query EC2 metadata. |
| **`--set replicaCount=1`** | Number of LBC controller Pods to run. | **Lab:** `1` saves RAM on `2 × c7i-flex.large`. **Real Production:** **`2`** (with leader election) for zero-downtime HA during node drains/upgrades! |
| **`--wait`** | Blocks your terminal until the Deployment reaches `Ready`. | Catches startup errors immediately instead of silently returning `"deployed"` while the Pod is crashing. |

### Common Gotchas & Interview Takeaways

* **IMDSv2 `hop limit = 1` trap:** When you harden nodes to block Pods from reaching EC2 metadata (`169.254.169.254`), LBC **cannot auto-detect `region` or `vpcId`** — explicitly passing `--set region=...` and `--set vpcId=...` is mandatory in hardened production clusters!
* **Typo in `serviceAccount.name`:** Even one wrong character breaks Pod Identity silently, causing LBC to crash with `AccessDenied` / `NoCredentialProviders`.

---

## Q3: How does AWS Load Balancer Controller authenticate to AWS without static access keys?

### Short Summary

It uses **EKS Pod Identity** (`pods.eks.amazonaws.com`): we bound `(kube-system, aws-load-balancer-controller)` to **`voiceseek-lbc-pod-role`** (which carries AWS's official **`AWSLoadBalancerControllerIAMPolicy`**). When the LBC Pod starts, the **`eks-pod-identity-agent`** DaemonSet automatically injects short-lived, auto-rotating STS credentials — zero static AWS keys stored anywhere!

---

### Detailed Explanation

```text
Pod (kube-system / aws-load-balancer-controller)
   └──► eks-pod-identity-agent (local DaemonSet on node)
           └──► EKS Auth API checks Pod Identity Association
                   └──► Assumes IAM Role: voiceseek-lbc-pod-role
                           └──► Calls ELB/EC2/ACM/WAF APIs (short-lived STS tokens!)
```

* Notice we did **NOT** pass any `eks.amazonaws.com/role-arn` annotation (`serviceAccount.annotations`). That annotation is only for **legacy IRSA** (OIDC). With **EKS Pod Identity**, AWS resolves the mapping automatically by `(clusterName, namespace, serviceAccountName)`!

### Common Gotchas & Interview Takeaways

* **Don't mix IRSA annotation + Pod Identity:** Keep `serviceAccount.annotations` empty when using EKS Pod Identity.
* **Verify anytime:** `aws eks list-pod-identity-associations --cluster-name voiceseek-eks-prod --region us-east-2 --output table` shows whether the binding is active.

---

## Q4: What do `kubectl get deployment -n kube-system aws-load-balancer-controller` and `kubectl get ingressclass` verify — and why is `Ingress` better than `type: LoadBalancer` Services?

### Short Summary

* **`kubectl get deployment -n kube-system aws-load-balancer-controller`** confirms the controller Pod is **`1/1 READY`** and running cleanly.
* **`kubectl get ingressclass`** confirms the **`alb`** `IngressClass` exists (so any `Ingress` with `ingressClassName: alb` gets picked up by LBC to create an AWS ALB!).

---

### Detailed Explanation

#### 1. Shared ALB (`Ingress` + `group.name`) vs. Plain `type: LoadBalancer` Services

| Approach | How Many AWS ALBs? | Monthly Base Cost (`us-east-2`) |
|---|---|---|
| **Plain `type: LoadBalancer` Service** (1 per app: `frontend`, `backend`, `dialer`, `jenkins`) | **4 separate ALBs** | **`~$65+/mo`** (4 × `~$16/mo` + LCU!) |
| **AWS LBC + `Ingress` (`alb.ingress.kubernetes.io/group.name: voiceseek-shared`)** | **1 shared ALB** (host/path routing!) | **`~$16/mo`** total for **all** services! |

#### 2. How Real-World Production Routes Traffic Through That 1 ALB

* `https://voiceseek.shumon.site/` → `frontend` Service (port `3000`)
* `https://api.voiceseek.shumon.site/` *(or `/api`)* → `backend` Service (port `4000`)
* `https://jenkins.shumon.site/` → `jenkins` Service (port `8080`, optionally IP-restricted / behind WAF!)
* **TLS Termination:** Uses **1 single free AWS ACM wildcard cert (`*.shumon.site`)** attached directly on the ALB listener (`443`)!

### Common Gotchas & Interview Takeaways

* **Missing `kubernetes.io/role/elb = 1` subnet tag:** Even when LBC is `1/1 READY`, creating an internet-facing `Ingress` will fail with *"couldn't auto-discover subnets"* unless public subnets have `kubernetes.io/role/elb = 1` (and private subnets have `kubernetes.io/role/internal-elb = 1` for internal ALBs).
* **Delete `Ingress` before destroying EKS:** In teardown (Phase 2), always delete Kubernetes `Ingress` objects *first* so LBC deletes the AWS ALB cleanly — otherwise the orphaned ALB blocks VPC/subnet deletion!
