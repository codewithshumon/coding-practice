# Step 3 — Mini-Step 3.3: Inspect `terraform output`

**Folder:** `push-aws/step-03-plan-and-apply/`  
**Cost:** Running stack cost  
**Previous:** [`02-run-terraform-apply.md`](./02-run-terraform-apply.md)  
**Next:** [`../step-04-post-apply-kubeconfig-and-secrets/01-configure-kubeconfig-and-verify-cluster.md`](../step-04-post-apply-kubeconfig-and-secrets/01-configure-kubeconfig-and-verify-cluster.md)

---

## 1. What You Need to Do

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
terraform output
```

---

## 2. Why We Are Doing It

* Captures `kubeconfig_cmd`, `ecr_repository_urls`, `rds_endpoint`, `valkey_primary_endpoint`, `media_bucket_name`, and Jenkins helper commands without opening the AWS Console.

---

## 3. What Will Happen After Doing It

* You have every endpoint and command needed for Steps 4–6 right in your terminal.
