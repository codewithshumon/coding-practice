# Step 6 — Mini-Step 6.1: Update Namecheap `CNAME` to the New Shared ALB

**Folder:** `push-aws/step-06-dns-cutover-and-verify/`  
**Previous:** [`../step-05-jenkins-setup-build-and-init-db/03-run-prisma-db-push.md`](../step-05-jenkins-setup-build-and-init-db/03-run-prisma-db-push.md)  
**Next:** [`02-verify-https-health-and-optional-stacks.md`](./02-verify-https-health-and-optional-stacks.md)

---

## 1. What You Need to Do

Get the new ALB DNS name:

```bash
kubectl get ingress -n voiceseek-prod
```

In **Namecheap → Domain List → `shumon.site` → Manage → Advanced DNS**, update the **`CNAME`** record:
* **Host:** `voiceseek` → **Value:** `<k8s-voiceseekshared-....us-east-2.elb.amazonaws.com>` (`TTL: 1 min`)
* *(If `enable_jenkins_ingress = true`, also point Host **`jenkins`** to the exact same ALB DNS!)*

---

## 2. Why We Are Doing It

* AWS ALBs rotate underlying IPs automatically — `CNAME` points your domain to the stable ALB DNS name with zero downtime.

---

## 3. What Will Happen After Doing It

* Within ~1–3 minutes, `https://voiceseek.shumon.site` resolves cleanly to your EKS shared ALB with a valid `*.shumon.site` green padlock!
