# Amazon EKS EBS CSI + KMS CMK `InvalidVolume.NotFound` Troubleshooting Q&A

**Services:** Amazon EKS (`v1.37`), Amazon EBS CSI Driver (`v1.69.1`), AWS KMS (`voiceseek-eks-kms`), IAM (`voiceseek-ebs-csi-pod-role`), CloudTrail, Helm (`v3`)  
**Topic:** Why CMK-Encrypted `gp3` PVCs Fail with Misleading `InvalidVolume.NotFound` Errors, Line-by-Line Breakdown of `VoiceSeekEBSCsiKMSPolicy` (`kms:CreateGrant` + `kms:GrantIsForAWSResource`), How `"Enable IAM User Permissions"` Evaluates Inline Policies, and Safely Clearing Stuck PVCs/Pods Before Retrying Helm

---

## Q1: Why did `pvc/jenkins` fail with `InvalidVolume.NotFound: The volume 'vol-...' does not exist` when creating a KMS-encrypted `gp3` disk?

### Short Summary

It is the classic **silent EBS + KMS CMK rollback**: **`ebs-csi-controller`** (running as `voiceseek-ebs-csi-pod-role`) called `ec2:CreateVolume` specifying our Customer Managed KMS Key (**`voiceseek-eks-kms`**), **EC2 lacked a KMS grant from that caller**, so AWS **aborted and deleted the volume milliseconds after starting it**. When the CSI driver polled `DescribeVolumes` a second later, the volume was already gone — producing the misleading **`InvalidVolume.NotFound`** error!

---

### Detailed Explanation

#### 1. How We Proved It (2 Diagnostic Commands)

* **`aws kms get-key-policy`:** Showed `Allow use of the key` and `Allow attachment of persistent resources` only listed **`AccountFullAccessRole`** — **not** `voiceseek-ebs-csi-pod-role`.
* **`aws cloudtrail lookup-events` (`CreateVolume`):** Proved the exact caller was **`voiceseek-ebs-csi-pod-role`** requesting `encrypted: true` with `masterEncryptionKeyId: ...5a41acce-...` (`gp3`, `10Gi`, `us-east-2c`).

#### 2. Why `AmazonEBSCSIDriverPolicy` Alone Wasn't Enough

* AWS's default managed policy **`AmazonEBSCSIDriverPolicy`** only grants broad EC2 volume permissions (`CreateVolume`, `AttachVolume`, etc.) — **it intentionally does NOT grant `kms:CreateGrant` / `kms:Decrypt` on your custom Customer Managed Keys (CMKs)**!
* Because EBS encrypts volumes asynchronously using KMS data keys, a missing KMS permission **never** says `AccessDenied` inside `kubectl describe pvc` — instead you see `InvalidVolume.NotFound` + `parameters on this idempotent request are inconsistent` on retry!

### Common Gotchas & Interview Takeaways

* **Interview gold:** *"If an EKS `gp3` PVC encrypted with a CMK hangs in `Pending` with `InvalidVolume.NotFound`, check **KMS permissions (`CreateGrant` + `GenerateDataKey*` + `Decrypt`)** on the **EBS CSI controller IAM role** — the volume was created and immediately rolled back by AWS!"*
* **Always double-check CloudTrail:** Kubernetes PVC events hide the real IAM caller; `cloudtrail lookup-events` (`CreateVolume` / `CreateGrant`) shows the exact role ARN and KMS key ID immediately.

---

## Q2: What does every single line of `aws iam put-role-policy ... VoiceSeekEBSCsiKMSPolicy` do?

### Short Summary

It attaches a **least-privilege inline IAM policy** to **`voiceseek-ebs-csi-pod-role`** scoped **strictly to our one KMS key (`5a41acce-...`)**, giving EBS CSI permission to **create AWS-resource grants** (`CreateGrant`) and encrypt/decrypt volume data keys so EKS nodes can attach and mount encrypted `gp3` disks.

---

### Detailed Explanation

#### Statement-by-Statement Breakdown Table

| Field / Action | Exact Meaning | Why It Matters |
|---|---|---|
| **`aws iam put-role-policy`** | Attaches an inline policy directly to **`voiceseek-ebs-csi-pod-role`**. | Scoped strictly to this one role (least privilege — doesn't open KMS to the whole account!). |
| **`kms:CreateGrant`, `ListGrants`, `RevokeGrant`** | Lets the CSI role delegate temporary key usage **to the AWS EBS/EC2 service**. | **Mandatory for encrypted EBS!** Without `CreateGrant`, EC2 can't keep decrypting the volume when nodes reboot or remount it. |
| **`Condition: kms:GrantIsForAWSResource: "true"`** | Security guardrail: allows grants **ONLY to AWS services** (like EBS/EC2), **NOT** to arbitrary IAM users! | Industry best practice — blocks lateral credential abuse even if a Pod is compromised. |
| **`kms:Encrypt`, `Decrypt`, `ReEncrypt*`, `GenerateDataKey*`, `DescribeKey`** | Standard symmetric data-key actions required by EC2 to generate and unwrap the volume's AES-256 disk key. | Scoped strictly to **`arn:aws:kms:us-east-2:043699392309:key/5a41acce-...`** (NOT `Resource: "*"`!). |

#### Why Didn't We Have to Edit the KMS Key Policy Too?

* Because our **`voiceseek-eks-kms`** key policy already includes **`"Sid": "Enable IAM User Permissions"`** granting `kms:*` to **`arn:aws:iam::043699392309:root`**.
* In AWS KMS, delegating to `:root` means **any IAM role inside the account** can use the key as long as its **IAM identity policy** explicitly allows it — which `VoiceSeekEBSCsiKMSPolicy` now does!

### Common Gotchas & Interview Takeaways

* **Zero wildcard `Resource: "*"`:** Always lock KMS policies to the exact CMK ARN.
* **Cross-account / strict compliance prod:** If your security team *removes* the `:root` delegation statement from a CMK key policy, you must list `voiceseek-ebs-csi-pod-role` directly inside the KMS **key policy** itself (IAM inline policy alone won't work).

---

## Q3: Why did we delete `pvc/jenkins` (`--wait=false`) and `pod/jenkins-0` (`--force --grace-period=0`) before re-running `helm upgrade --install`?

### Short Summary

Because the old failed `pvc/jenkins` got poisoned with **`AlreadyExists: parameters on this idempotent request are inconsistent`** after 11 failed retries, deleting it (plus forcing the stuck `Pending` Pod down) clears that bad retry state so **`helm upgrade --install`** cleanly creates a **fresh PVC**, binds a new `10Gi gp3` encrypted volume in ~5 seconds, and boots Jenkins!

---

### Detailed Explanation

| Command | Exact Meaning |
|---|---|
| **`kubectl delete pvc jenkins -n jenkins --wait=false`** | Marks the stuck PVC for deletion without blocking the terminal (Kubernetes waits until the Pod releases it — hence deleting the Pod next!). |
| **`kubectl delete pod jenkins-0 -n jenkins --force --grace-period=0`** | Immediately terminates the unscheduled `Pending` Pod (`0s` grace period) so the PVC finalizer finishes and frees the claim name `jenkins`. |
| **`2>/dev/null \|\| true`** | Safely ignores `"not found"` if `jenkins-0` was already cleared. |
| **`helm upgrade --install jenkins ... --wait --timeout 8m`** | Re-applies the release idempotently (recreates the PVC + StatefulSet Pod cleanly) and waits up to 8 min for plugins + JVM startup. |

### Common Gotchas & Interview Takeaways

* **Never run `--force --grace-period=0` blindly on stateful production Pods** with active databases (can cause disk corruption/multi-attach) — here `jenkins-0` was **`0/2 Pending`** with zero mounted volume, so it was 100% safe!
* **Verify the real encrypted disk in AWS Console:** Once `pvc/jenkins` shows **`Bound`**, open **EC2 → Elastic Block Store → Volumes** — you'll see a `10 GiB gp3` volume marked **`Encrypted: Yes`** with KMS key **`5a41acce-...`**!
