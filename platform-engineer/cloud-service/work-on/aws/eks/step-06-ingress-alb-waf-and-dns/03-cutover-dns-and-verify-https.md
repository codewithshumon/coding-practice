# EKS Step 6 — Mini-Step 6.3: Cutover DNS (`Namecheap CNAME` / ExternalDNS) & Verify HTTPS

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-06-ingress-alb-waf-and-dns/`  
**Cost:** **`$0.00`** (Namecheap DNS) or `~$0.50/mo` (Route 53 Hosted Zone + ExternalDNS)  
**Previous:** [`02-attach-acm-waf-and-ingress.md`](./02-attach-acm-waf-and-ingress.md)  
**Next:** [`../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md`](../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md)

---

## 1. Update DNS Record
* **Namecheap → Advanced DNS:**
  * Type: **`CNAME Record`** · Host: **`voiceseek`** · Value: **`<ALB_ADDRESS_FROM_KUBECTL>`** · TTL: **`1 min`**
* *(Later if you expose Jenkins publicly at `https://jenkins.shumon.site`, add a second CNAME `jenkins` → same shared ALB address!)*

## 2. Verify DNS & TLS (After Step 7 Deploys Pods)
```bash
dig +short voiceseek.shumon.site
curl -I http://voiceseek.shumon.site       # Expect 301 -> https://
curl -sS https://voiceseek.shumon.site/health
```

---

## 3. Next Step
Proceed to **[`../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md`](../step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md)**.
