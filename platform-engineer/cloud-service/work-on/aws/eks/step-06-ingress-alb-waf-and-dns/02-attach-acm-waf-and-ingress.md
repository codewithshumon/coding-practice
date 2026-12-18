# EKS Step 6 — Mini-Step 6.2: Create Shared ALB Ingress with ACM Wildcard TLS & WAFv2

**Folder:** `eks/step-06-ingress-alb-waf-and-dns/`  
**Cost:** ALB `~$0.0225/hr` + WAFv2 `~$0.012/hr` (`~$9/mo` prorated)  
**Previous:** [`01-install-aws-load-balancer-controller.md`](./01-install-aws-load-balancer-controller.md)  
**Next:** [`03-cutover-dns-and-verify-https.md`](./03-cutover-dns-and-verify-https.md)

---

## 1. Kubernetes `Ingress` (`voiceseek-ingress.yaml`)
Uses your **existing `$0.00` ACM Wildcard Certificate (`shumon.site`)** + `target-type: ip` (routes straight to Pod IPs, bypassing `kube-proxy` extra hop!):

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: voiceseek-ingress
  namespace: voiceseek-prod
  annotations:
    kubernetes.io/ingress.class: alb
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/group.name: voiceseek-shared
    alb.ingress.kubernetes.io/listen-ports: '[{"HTTP":80},{"HTTPS":443}]'
    alb.ingress.kubernetes.io/ssl-redirect: "443"
    alb.ingress.kubernetes.io/ssl-policy: ELBSecurityPolicy-TLS13-1-2-2021-06
    alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-45f4-45dc-8948-db01464c5246
    alb.ingress.kubernetes.io/healthcheck-path: /health
    alb.ingress.kubernetes.io/target-group-attributes: stickiness.enabled=true,stickiness.lb_cookie.duration_seconds=86400,deregistration_delay.timeout_seconds=30
    # Optional WAFv2 ACL ARN:
    # alb.ingress.kubernetes.io/wafv2-acl-arn: <YOUR_WAF_ARN>
spec:
  rules:
    - host: voiceseek.shumon.site
      http:
        paths:
          - path: /api/v1
            pathType: Prefix
            backend: { service: { name: voiceseek-backend, port: { number: 4000 } } }
          - path: /webhooks
            pathType: Prefix
            backend: { service: { name: voiceseek-backend, port: { number: 4000 } } }
          - path: /socket.io
            pathType: Prefix
            backend: { service: { name: voiceseek-backend, port: { number: 4000 } } }
          - path: /health
            pathType: Prefix
            backend: { service: { name: voiceseek-backend, port: { number: 4000 } } }
          - path: /
            pathType: Prefix
            backend: { service: { name: voiceseek-frontend, port: { number: 3000 } } }
```

---

## 2. Verification & Next Step
```bash
kubectl get ingress -n voiceseek-prod
```
Copy the `ADDRESS` (`k8s-voiceseek-...us-east-2.elb.amazonaws.com`) and go to **[`03-cutover-dns-and-verify-https.md`](./03-cutover-dns-and-verify-https.md)**.
