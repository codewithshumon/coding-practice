# Step 4 — Mini-Step 4.2: Install 6 Managed Add-ons & All 7 Pod Identity Associations

**Folder:** `instructions/step-04-eks-control-plane-and-nodes/`  
**Target File:** `../../eks-cluster.tf`  
**Cost:** **`$0.00`** (AWS managed add-ons included with EKS)  
**Previous:** [`01-create-eks-control-plane-and-access.md`](./01-create-eks-control-plane-and-access.md)  
**Next:** [`03-create-system-node-group-x86.md`](./03-create-system-node-group-x86.md)

---

## 1. What You Need to Do

Add to `eks-cluster.tf`:
* **6 Managed EKS Add-ons (`aws_eks_addon`):**
  1. `vpc-cni` (`ENABLE_PREFIX_DELEGATION: "true"`, `WARM_PREFIX_TARGET: "1"`)
  2. `eks-pod-identity-agent`
  3. `coredns` *(depends on system node group)*
  4. `kube-proxy`
  5. `metrics-server` *(needed for HPA!)*
  6. `aws-ebs-csi-driver` *(bound via Pod Identity to `voiceseek-ebs-csi-pod-role`!)*
* **All 7 `aws_eks_pod_identity_association` bindings:** `ebs-csi-controller-sa`, `karpenter`, `backend-sa`, `dialer-sa`, `external-secrets`, `aws-load-balancer-controller`, `jenkins-agent-sa`.

---

## 2. Why We Are Doing It

* **Prevents Phase 1 `CrashLoopBackOff` on `ebs-csi-controller`:** Attaching `pod_identity_association` directly inside Terraform means `aws-ebs-csi-driver` boots `6/6 Running` on the very first deploy!
* **Prefix Delegation:** Dramatically increases max Pods per `c7i-flex.large` node so workloads aren't artificially capped by ENI IP limits.

---

## 3. What Will Happen After Doing It

* Every core EKS controller, DNS, metrics, storage driver, and IAM Pod Identity binding is live and self-healing.
