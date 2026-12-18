# AWS IAM Role Deletion Order & `DeleteConflict` Cleanup Q&A

**Services:** AWS IAM (Roles, Managed Policies, Inline Policies, EC2 Instance Profiles), AWS CLI v2  
**Topic:** Why `aws iam delete-role` Fails with `DeleteConflict`, The Exact `4`-Step IAM Cleanup Loop (`detach-role-policy` → `delete-role-policy` → `remove-role-from-instance-profile` → `delete-instance-profile` → `delete-role`), and Why Recreating Clean IAM Roles Beats Importing Old Console Policies

---

## Q1: Why does `aws iam delete-role` fail with `DeleteConflict` unless you detach policies and remove Instance Profiles first?

### Short Summary

AWS IAM protects active permissions from dangling references by **refusing to delete any IAM Role (`409 DeleteConflict`)** that still has **attached managed policies**, **embedded inline policies**, or an **associated EC2 Instance Profile**. Before `aws iam delete-role` can succeed, you must programmatically strip all three attachments in order — and delete the empty Instance Profile wrapper too!

---

### Detailed Explanation

#### 1. Easy Mental Model: Stripping Badges & Unclipping the Lanyard Before Deleting an Employee ID

* An **IAM Role** doesn't just sit alone — it wears:
  1. **AWS/Customer Managed Policies** (clipped onto the badge),
  2. **Inline Role Policies** (written directly inside the badge), and
  3. **EC2 Instance Profiles** (the plastic lanyard holder EC2 uses to attach the role to VMs).
* AWS won't shred the badge until you unclip every managed policy, erase every inline policy, and pull the badge out of every Instance Profile lanyard!

#### 2. Explaining Every Step of the IAM Cleanup Loop We Ran

```bash
for R in voiceseek-frontend-ec2-role voiceseek-backend-ec2-role ...; do
  # 1. Detach AWS/Customer Managed Policies (e.g., AmazonSSMManagedInstanceCore)
  for ARN in $(aws iam list-attached-role-policies --role-name "$R" --query 'AttachedPolicies[].PolicyArn' --output text); do
    aws iam detach-role-policy --role-name "$R" --policy-arn "$ARN"
  done
  # 2. Delete embedded Inline Policies (e.g., scoped S3/KMS policy)
  for POL in $(aws iam list-role-policies --role-name "$R" --query 'PolicyNames[]' --output text); do
    aws iam delete-role-policy --role-name "$R" --policy-name "$POL"
  done
  # 3. Unlink role from each Instance Profile, then delete the Instance Profile ($0.00)
  for PROF in $(aws iam list-instance-profiles-for-role --role-name "$R" --query 'InstanceProfiles[].InstanceProfileName' --output text); do
    aws iam remove-role-from-instance-profile --instance-profile-name "$PROF" --role-name "$R"
    aws iam delete-instance-profile --instance-profile-name "$PROF"
  done
  # 4. Now DeleteRole succeeds cleanly!
  aws iam delete-role --role-name "$R"
done
```

#### 3. How `terraform destroy` Avoids This Automatically

* When IAM roles, `aws_iam_role_policy_attachment`, `aws_iam_role_policy`, and `aws_iam_instance_profile` are **managed in `terraform.tfstate`**, Terraform builds the reverse dependency graph and calls `DetachRolePolicy`, `DeleteRolePolicy`, `RemoveRoleFromInstanceProfile`, `DeleteInstanceProfile`, and `DeleteRole` automatically in the right order!

#### 4. How It Is Used in Real-World Production

* **Sandbox Reset & Account Decommissioning:** Platform teams run `aws-nuke` or scripted IAM cleanup loops like this when migrating legacy Console-created IAM roles into Terraform/OpenTofu control.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Leaving Orphaned Instance Profiles Behind:** If you run `remove-role-from-instance-profile` without `delete-instance-profile`, the empty Instance Profile name (`voiceseek-frontend-ec2-role`) remains reserved in IAM and still blocks future creates with `EntityAlreadyExists`!

---

## Q2: Why did we delete the `6` leftover Console IAM Roles instead of running `terraform import` on all `18` Console resources?

### Short Summary

Those old Console IAM roles (`voiceseek-codebuild-role`, `voiceseek-*-ec2-role`) still contained **inline policies hardcoded to the deleted Step-10 KMS Key ARN (`2c0f4c51-...`)** and lacked `ManagedBy = terraform` tags. Unlike our confirmed FinOps email subscription (which needed external email verification so we imported it), recreating free IAM Roles/Profiles/SSM/CodeBuild via Terraform took **~10 seconds at `$0.00`** and guaranteed 100% clean alignment with the **new KMS key (`5e5dc8cb-...`)**.

---

### Detailed Explanation

#### 1. Decision Matrix: `terraform import` vs. Delete & Recreate

| Resource Type | External State / Human Action Required? | Best Choice | Why |
|---|---|---|---|
| **SNS Email Subscription / Monthly Budget** | **Yes** (email click confirmation + alert history) | **`terraform import`** | Avoids losing confirmed email subscription. |
| **Old IAM Roles / Inline Policies / SSM / CodeBuild** | **No** (pure config pointing to deleted VPC/KMS) | **Delete & let Terraform create fresh** | Zero stale KMS ARNs (`2c0f4c51-...`), clean `ManagedBy = terraform` tags, instant `$0.00`. |

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — IAM Propagation Delay:** Right after `iam:CreateRole` + `iam:CreateInstanceProfile`, wait a few seconds before launching EC2 (`packer build` or ASGs) — IAM is globally replicated and can take `5`–`15` seconds to propagate across EC2 regional control planes.

---

## Q3: Does `aws iam detach-role-policy` delete standalone Customer-Managed IAM Policies, and what other `$0.00` global/account leftovers exist?

### Short Summary

**No!** Calling **`aws iam detach-role-policy`** only unclips a managed policy from a role — if it was a **Customer-Managed Policy** you created manually (`--scope Local`, such as `voiceseek-frontend-deploy-and-kms-policy` from Console Step 6), it remains in IAM unattached at **`$0.00/mo`**. Similarly, duplicate `PENDING` AWS CodeConnections (`voiceseek-github-conn`) or old CodePipeline default buckets remain `$0.00` unless explicitly deleted with `aws iam delete-policy` / `aws codeconnections delete-connection`.

---

### Detailed Explanation

#### 1. Managed Policy Cleanup Check (`$0.00` Global Metadata)

* Inline policies (`aws_iam_role_policy` / `delete-role-policy`) disappear forever when deleted from a role.
* Standalone Customer-Managed Policies (`aws iam list-policies --scope Local`) survive `detach-role-policy` and require `aws iam delete-policy --policy-arn <arn>` (after deleting non-default policy versions if any exist) if you want zero leftover IAM policy objects.

#### 2. Complete Checklist of Harmless `$0.00` Account Clutter You Can Either Delete or Keep

| Leftover Item | Cost | Recommended Action |
|---|---|---|
| **Unattached Customer-Managed Policies (`--scope Local`)** | `$0.00` | Delete via `delete-policy` for a spotless IAM console. |
| **Duplicate `PENDING` `voiceseek-github-conn` connections** | `$0.00` | Delete the `PENDING` duplicates; optionally keep the `1` `AVAILABLE` connection for EKS! |
| **ACM Wildcard Cert (`shumon.site`)** | `$0.00` | Keep for **Track 3: Amazon EKS** Ingress HTTPS (avoids repeating DNS validation!). |
