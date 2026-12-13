# Step 5 — Mini-Step 5.2: Initialize RDS PostgreSQL Tables (`prisma db push`) via SSM

**Folder:** `push-aws/step-05-build-bundles-and-init-db/`  
**Cost:** `$0.00` (SSM Session Manager uses your existing PrivateLink endpoints)  
**Previous:** [`01-trigger-codepipeline-build-and-deploy.md`](./01-trigger-codepipeline-build-and-deploy.md)  
**Next:** [`../step-06-dns-cutover-and-verify/01-update-namecheap-cname.md`](../step-06-dns-cutover-and-verify/01-update-namecheap-cname.md)

---

## 1. What You Need to Do

1. Find the running Backend EC2 instance ID:
   ```bash
   BACKEND_ID=$(aws ec2 describe-instances --region us-east-2 \
     --filters "Name=tag:Role,Values=backend" "Name=instance-state-name,Values=running" \
     --query 'Reservations[0].Instances[0].InstanceId' --output text)
   echo "Backend Instance: $BACKEND_ID"
   ```
2. Open a zero-SSH **SSM Session** into that private Backend EC2 instance (or open Fleet Manager / Session Manager in AWS Console):
   ```bash
   aws ssm start-session --target "$BACKEND_ID" --region us-east-2
   ```
3. Inside the Backend EC2 shell, push the Prisma schema into your empty RDS PostgreSQL database (`voiceseek`) and restart the backend service:
   ```bash
   sudo bash -lc 'set -a; source /run/voiceseek/backend.env; set +a; cd /opt/voiceseek/backend && ./node_modules/.bin/prisma db push'
   sudo systemctl restart voiceseek-backend
   curl -sS http://127.0.0.1:4001/health; echo ""
   ```
   *(Optional: also run `npx tsx prisma/seed.ts` or your seed command if you need initial demo/admin login users!)*

---

## 2. Why We Are Doing It

* Terraform creates an **empty** PostgreSQL database (`voiceseek`) with zero tables.
* RDS sits inside **Isolated Data Subnets** (`publicly_accessible = false`, locked by `voiceseek-db-sg` + `voiceseek-prod-data-nacl`), so your laptop cannot reach RDS directly. Running Prisma from inside a Private App Backend EC2 via **SSM Session Manager** executes schema setup securely with **zero SSH port `22`**!

---

## 3. What Will Happen After Doing It

* Prisma prints `Your database is now in sync with your Prisma schema.`
* Backend `/health` returns `{"success":true,"data":{"status":"ok","db":"connected","redis":"connected","dialer":"connected"}}`.
* All 3 Target Groups (`frontend`, `backend`, `dialer`) show **`Healthy`**!
