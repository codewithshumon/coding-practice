# EKS Step 6 — Mini-Step 6.2: Create Shared ALB `Ingress` (ACM Wildcard TLS + Optional WAFv2)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-06-ingress-alb-waf-and-dns/`  
**Cost:** Shared ALB **`~$0.0225/hr`** + Optional WAFv2 `~$0.012/hr` (`~$9/mo` prorated)  
**Previous:** [`01-install-aws-load-balancer-controller.md`](./01-install-aws-load-balancer-controller.md)  
**Next:** [`03-cutover-dns-and-verify-https.md`](./03-cutover-dns-and-verify-https.md)

---

## 1. Key Annotations Explained

| Annotation | Value | Why |
|---|---|---|
| `alb.ingress.kubernetes.io/scheme` | `internet-facing` | Places ALB in your 3 **Public** subnets tagged `kubernetes.io/role/elb=1` |
| `alb.ingress.kubernetes.io/target-type` | **`ip`** | Sends traffic **straight to Pod IPs** (skips extra NodePort hop!) |
| `alb.ingress.kubernetes.io/group.name` | **`voiceseek-shared`** | Merges multiple Ingresses (app + **Jenkins UI**) onto **1 ALB**! |
| `alb.ingress.kubernetes.io/ssl-redirect` | `"443"` | Forces `HTTP:80 → 301 HTTPS:443` |
| `alb.ingress.kubernetes.io/certificate-arn` | `arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-45f4-45dc-8948-db01464c5246` | Reuses your existing **`$0.00` wildcard `*.shumon.site` ACM cert**! |
| `alb.ingress.kubernetes.io/target-group-attributes` | `stickiness.enabled=true,...deregistration_delay.timeout_seconds=30` | Keeps **Socket.IO** sessions sticky & speeds rolling deploys! |

## 2. Apply `voiceseek-ingress.yaml`
*(Routes `/api/v1`, `/webhooks`, `/socket.io`, `/health` → `voiceseek-backend:4000`, and `/` → `voiceseek-frontend:3000`.)*

---

## 3. Verification & Immediate Next Step
```bash
kubectl get ingress -n voiceseek-prod
```
Wait ~1–2 min for `ADDRESS` (`k8s-voiceseek-...us-east-2.elb.amazonaws.com`), then go to **[`03-cutover-dns-and-verify-https.md`](./03-cutover-dns-and-verify-https.md)**.
