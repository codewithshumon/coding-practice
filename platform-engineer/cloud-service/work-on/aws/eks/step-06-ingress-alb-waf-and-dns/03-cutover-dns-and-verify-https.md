# EKS Step 6 — Mini-Step 6.3: Update DNS (`CNAME` / ExternalDNS) & Verify HTTPS

**Folder:** `eks/step-06-ingress-alb-waf-and-dns/`  
**Cost:** `$0.00` (Namecheap DNS) or `~$0.50/mo` (Route 53 Hosted Zone + ExternalDNS automation)  
**Previous:** [`02-attach-acm-waf-and-ingress.md`](./02-attach-acm-waf-and-ingress.md)  
**Next:** [`../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md`](../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md)

---

## 1. Point Domain to EKS Ingress ALB
* **Namecheap:** `CNAME` record → Host: **`voiceseek`** → Value: **`<ALB_ADDRESS_FROM_KUBECTL>`** (`Automatic` / `1 min` TTL).
* *(Enterprise prod uses **Route 53 + ExternalDNS** so Kubernetes automatically creates/updates DNS records straight from `Ingress` hosts!)*

## 2. Verify Live Once Workloads Are Deployed (Step 7)
```bash
dig +short voiceseek.shumon.site
curl -I http://voiceseek.shumon.site       # Expect 301 -> https://
curl -sS https://voiceseek.shumon.site/health
```

---

## 3. Next Step
Proceed to **[`../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md`](../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md)**.
