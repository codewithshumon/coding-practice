# Step 7 — Mini-Step 7.1: Empty Versioned S3 Buckets & Run `terraform destroy` (`$0.00/hr`)

**Folder:** `push-aws/step-07-teardown-cost-control/`  
**Cost:** Returns your AWS account to **`$0.00/hr`**!  
**Previous:** [`../step-06-dns-cutover-and-verify/02-verify-https-health-and-logs.md`](../step-06-dns-cutover-and-verify/02-verify-https-health-and-logs.md)

---

## 1. What You Need to Do

When you finish testing your live deployment and want hourly charges stopped:

1. **Empty all 3 S3 buckets** (required because `Bucket Versioning = Enabled` prevents AWS from deleting non-empty buckets during `terraform destroy` — note we intentionally kept `force_destroy` off as a production safety guard!):
   ```bash
   ACCOUNT_ID="043699392309"
   for BUCKET in \
     "voiceseek-prod-vpc-flow-logs-${ACCOUNT_ID}" \
     "voiceseek-prod-media-${ACCOUNT_ID}" \
     "voiceseek-prod-deploy-artifacts-${ACCOUNT_ID}"; do
     echo "Emptying s3://${BUCKET}..."
     aws s3api list-object-versions --bucket "$BUCKET" --region us-east-2 \
       --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}' --output json > /tmp/del_objs.json
     jq -e '.Objects != null' /tmp/del_objs.json >/dev/null && \
       aws s3api delete-objects --bucket "$BUCKET" --delete file:///tmp/del_objs.json --region us-east-2 >/dev/null || true
     aws s3api list-object-versions --bucket "$BUCKET" --region us-east-2 \
       --query '{Objects: DeleteMarkers[].{Key:Key,VersionId:VersionId}}' --output json > /tmp/del_markers.json
     jq -e '.Objects != null' /tmp/del_markers.json >/dev/null && \
       aws s3api delete-objects --bucket "$BUCKET" --delete file:///tmp/del_markers.json --region us-east-2 >/dev/null || true
   done
   rm -f /tmp/del_objs.json /tmp/del_markers.json
   ```
2. **Ensure `export TF_VAR_db_password="..."` is set in your shell**, then run `terraform destroy`:
   ```bash
   cd /mnt/D/acoscale-company/voiceseek/infra
   terraform destroy
   ```
   Review the list of resources to be destroyed and type **`yes`**.
3. *(Optional)* Deregister your Packer Golden AMI + delete its EBS snapshot (`$0.20/mo`) and delete the CloudWatch Log Groups if you don't want `2`-week retention logs kept (`$0.00` under 5 GB Free Tier).

---

## 2. Why We Are Doing It

* Unlike manual console teardown (which takes 20–30 minutes deleting dependencies in strict reverse order: ASGs → LTs → ALBs → Endpoints → NAT GW → VPC → RDS → Valkey), **`terraform destroy` deletes all ~80 resources cleanly in exact reverse dependency order with ONE command**.
* Keeping `force_destroy = false` (default) on S3 buckets protects real production buckets from accidental data loss; emptying them explicitly first makes lab teardown deliberate and safe.

---

## 3. What Will Happen After Doing It

* Prints `Destroy complete! Resources: ~80 destroyed.`
* `voiceseek-prod-kms` enters a harmless **7-day pending deletion window (`$0.00/mo`)**.
* Your NAT Gateway (`$32/mo`), ALBs (`$32/mo`), WAF (`$9/mo`), RDS, Valkey, and EC2 instances are all terminated — **account cost drops back to `$0.00/hr`!**
