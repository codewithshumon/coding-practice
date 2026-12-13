# Mini-Step T6: Target Groups, Public & Internal ALBs, Launch Templates & ASGs

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T6` of `T7`  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/alb-asg.tf`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/alb-asg.tf`  
**Previous:** [`05-s3-rds-and-elasticache.md`](./05-s3-rds-and-elasticache.md) (`storage-data.tf`)  
**Next:** `07-ci-cd-budget-and-outputs.md` (`ci-cd-budget.tf`, `outputs.tf`)

---

## Quick Reference Table (`alb-asg.tf` Resources)

| Resource Block | What It Provisions | Key Production Practice |
|---|---|---|
| `aws_lb_target_group.tiers` (`for_each`) | `frontend` (`:3000`, `/`), `backend` (`:4000`, `/health`, Sticky), `dialer` (`:8080`, `/health`) | `deregistration_delay = 30` matches `systemd` `TimeoutStopSec=35`; `lb_cookie` stickiness enables Socket.IO polling → WebSocket upgrade! |
| `aws_lb.internal` + `aws_ssm_parameter.dialer_url` | `voiceseek-dialer-internal-alb` (`HTTP:8080`) + `/voiceseek/prod/dialer-url` | Automatic SSM service discovery: Backend EC2s read the Internal ALB DNS dynamically at boot via `fetch-secrets.sh`. |
| `aws_lb.public` + `aws_wafv2_web_acl_association.public_alb` | `voiceseek-prod-alb` (`Public` subnets, `voiceseek-alb-sg`) + attaches `voiceseek-prod-waf` | Protects Layer-7 ingress with WAFv2 and enforces TLS `1.3`/`1.2` (`ELBSecurityPolicy-TLS13-1-2-2021-06`). |
| `aws_lb_listener.public_http` / `public_https` + `backend_paths` | `80 → 443` `301` redirect; `443` forwards `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health` to Backend (default → Frontend) | Mirrors exact production path-based routing behind one domain (`voiceseek.shumon.site`). |
| `aws_launch_template.tiers` (`for_each`) | 3 Graviton `t4g.micro` Launch Templates with Packer Golden AMI, KMS `20 GiB gp3`, IMDSv2 + `user_data` | `http_tokens = "required"`, `hop_limit = 1`, **`instance_metadata_tags = "enabled"`** so `fetch-secrets.sh` detects `Role` tag via IMDSv2! |
| `aws_autoscaling_group.tiers` + `aws_autoscaling_policy.cpu` | 3 ASGs (`1`–`3` instances, `ELB` health checks, `180s` grace, Rolling `instance_refresh` `100%`/`200%`, CPU `60%` scaling) | `depends_on` ensures RDS, Valkey, Secrets Manager, and `/voiceseek/prod/dialer-url` exist before EC2s boot. |

---

## Deep Dive: Key Terraform & AWS Production Patterns in `alb-asg.tf`

1. **Why `$${BUCKET}` (Double Dollar Sign) Inside `user_data` Heredoc:**
   - Inside Terraform strings (`<<-EOF ... EOF`), `${...}` is Terraform interpolation (`${each.key}`, `${var.aws_region}`). Whenever you want a literal Bash variable (`${BUCKET}`), escaping it as **`$${BUCKET}`** stops Terraform from trying to evaluate `BUCKET` as a Terraform variable!
2. **Why `update_default_version = true` + `version = "$Latest"`:**
   - Whenever User-Data or `var.golden_ami_id` changes in `launch_template`, `update_default_version = true` updates the default version and `"$Latest"` on the ASG ensures the next `InstanceRefresh` immediately rolls out the new AMI/User-Data!
3. **Why `instance_metadata_tags = "enabled"`:**
   - `fetch-secrets.sh` queries `http://169.254.169.254/latest/meta-data/tags/instance/Role` via IMDSv2 to auto-detect whether an EC2 instance is `frontend`, `backend`, or `dialer`. Without `instance_metadata_tags = "enabled"`, that IMDS endpoint returns `404 Not Found`!
4. **Why `tag { ... propagate_at_launch = true }` on `aws_autoscaling_group`:**
   - ASGs do not support standard `tags = {}` maps like other AWS resources; `propagate_at_launch = true` stamps `Name` and `Role` onto every EC2 instance launched by the ASG.
