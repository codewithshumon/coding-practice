# Step 5 — Mini-Step 5.3: Push Prisma Database Schema to RDS PostgreSQL

**Folder:** `push-aws/step-05-jenkins-setup-build-and-init-db/`  
**Previous:** [`02-create-job-and-run-buildkit-pipeline.md`](./02-create-job-and-run-buildkit-pipeline.md)  
**Next:** [`../step-06-dns-cutover-and-verify/01-update-namecheap-cname.md`](../step-06-dns-cutover-and-verify/01-update-namecheap-cname.md)

---

## 1. What You Need to Do

Run Prisma schema sync directly inside the `backend` Pod (uses the mounted `rds-ca-bundle` strict TLS cert automatically and skips `pnpm` Corepack warnings!):

```bash
kubectl exec -n voiceseek-prod deploy/backend -- ./node_modules/.bin/prisma db push
```

---

## 2. Why We Are Doing It

* Creates all PostgreSQL tables in `voiceseek` on the fresh Terraform-provisioned RDS instance over strict TLS.

---

## 3. What Will Happen After Doing It

* Prisma prints: **`Your database is now in sync with your Prisma schema.`** (~300ms).
