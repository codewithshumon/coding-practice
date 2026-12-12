# AWS Practice Memory & Step-by-Step Rules

* **Active Rule:** Always follow [../../../../.agents/rules/aws-step-by-step-guide.md](../../../../.agents/rules/aws-step-by-step-guide.md).
* **Q&A Permission Rule (Mandatory):** Whenever working on any new AWS service, feature, or topic (unless user says `skip QnA`), write a **separate Q&A file per topic** in `QnA/aws/` matching the `waf-and-edge-security-qna.md` structure — **AND ALWAYS show the proposed question(s) + file name(s) and ask the user for permission BEFORE generating answers or writing any Q&A file.**
* **Topic Q&A Knowledge Base:** `/mnt/D/coding-practice/platform-engineer/cloud-service/QnA/aws/` (auto-create/update topic files on every question; current: `vpc-and-subnets-qna.md`, `s3-object-storage-qna.md`, `security-groups-and-network-acls-qna.md`, `waf-and-edge-security-qna.md`, `iam-kms-and-secrets-qna.md`, `secrets-manager-qna.md`, `rds-and-rds-proxy-qna.md`, `elasticache-valkey-and-redis-qna.md`, `golden-ami-packer-and-graviton-qna.md`, `ssm-session-manager-zero-ssh-qna.md`, `ec2-deployment-and-ci-cd-architecture-qna.md`, `codepipeline-codebuild-and-codeconnections-qna.md`, `observability-logging-and-nginx-qna.md`, `acm-ssl-certificates-qna.md`, `application-load-balancer-qna.md`, `target-groups-and-health-checks-qna.md`, `launch-templates-and-auto-scaling-qna.md`, `parameter-store-service-discovery-and-tmpfs-qna.md`, `dns-cutover-and-production-troubleshooting-qna.md`).
* **Tracks:**
  1. `fargate/` — **COMPLETED**
  2. `ec2/` — **IN PROGRESS** (`Step 1`–`Step 8` COMPLETED: live HTTPS verified at `https://voiceseek.shumon.site` + `/health`; next: **Step 9** Pipeline Auto-Deploy / CloudWatch check or **Step 10** Cost-Control / Teardown)
  3. `eks/` — **UPCOMING**
