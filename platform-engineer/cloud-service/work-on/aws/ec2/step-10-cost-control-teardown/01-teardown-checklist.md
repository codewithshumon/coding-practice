# Step 10: Safe Dependency-Ordered Teardown (`$0.00` Ongoing Bill)

**Step:** Step 10 — FinOps Clean Teardown (`step-10-cost-control-teardown`)  
**Previous:** [03-add-deploy-stage-to-codepipeline.md](../step-09-ci-cd-auto-deploy/03-add-deploy-stage-to-codepipeline.md)

---

## Hourly Cost Ranking of Running EC2-Track Resources (`us-east-2`)

| Order | Resource(s) | Approx. Hourly / Monthly Rate (Beyond Free Tier) |
|---|---|---|
| **1** | **6 Interface VPC Endpoints** (`ssm`, `ssmmessages`, `ec2messages`, `secretsmanager`, `logs`, `monitoring`) | **`~$0.060/hr`** (`~$43.80/mo`) |
| **2** | **NAT Gateway (`voiceseek-prod-nat-2a`) + Elastic IP** | **`~$0.045/hr`** (`~$32.85/mo`) |
| **3** | **2 Application Load Balancers** (`voiceseek-prod-alb`, `voiceseek-dialer-internal-alb`) | **`~$0.045/hr`** (`~$32.85/mo`) |
| **4** | **3 Auto Scaling Groups / `t4g.micro` EC2s + 60 GB `gp3`** | **`~$0.024/hr`** (`~$17/mo` when Free Tier 750h exceeded) |
| **5** | **RDS `voiceseek-prod-db` (`db.t4g.micro`) + ElastiCache `voiceseek-prod-redis` (`cache.t4g.micro`)** | **`~$0.016/hr` each** beyond Free Tier |
| **6** | **AWS WAFv2 (`voiceseek-prod-waf`)** | **`~$0.014/hr`** (`$10.00/mo`) |
| **7** | **3 Secrets Manager Secrets (`$1.20/mo`), KMS Key (`$1.00/mo`), Golden AMI Snapshot (`~$1.60/mo`), S3** | **`~$4/mo` total** |

---

## Safe Dependency-Ordered Deletion Sequence (Mini-Steps `10.1` – `10.7`)

1. **`10.1` — Delete 3 Auto Scaling Groups (`voiceseek-frontend-asg`, `voiceseek-backend-asg`, `voiceseek-dialer-asg`)** *(plus optional Launch Templates)*
2. **`10.2` — Delete Both ALBs (`voiceseek-prod-alb`, `voiceseek-dialer-internal-alb`) → 3 Target Groups → `voiceseek-prod-waf` (WAFv2)**
3. **`10.3` — Delete All 6 Interface Endpoints (`vpce-...`) + NAT Gateway (`voiceseek-prod-nat-2a`) → Release Elastic IP (`52.14.31.230`)**
4. **`10.4` — Delete ElastiCache (`voiceseek-prod-redis`) & RDS (`voiceseek-prod-db` — disable Deletion Protection first, no final snapshot)** + Subnet Groups
5. **`10.5` — Deregister Golden AMI (`ami-096aab03fcd2eeab9`) & Delete Its 20 GB EBS Snapshot**
6. **`10.6` — Empty & Delete the 3 S3 Buckets + Delete CodePipeline / CodeBuild / CodeConnections**
7. **`10.7` — Delete Secrets Manager Secrets (`voiceseek/prod/{db,jwt,telephony}`), SSM Parameters, Schedule KMS Key Deletion (`7 days`), and Delete VPC (`voiceseek-prod-vpc`)**
