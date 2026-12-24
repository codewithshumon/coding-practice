# Step 6 — Mini-Step 6.2: Verify Live HTTPS, Target Groups & Optional Phase 3 Stacks

**Folder:** `push-aws/step-06-dns-cutover-and-verify/`  
**Previous:** [`01-update-namecheap-cname.md`](./01-update-namecheap-cname.md)  
**Next:** [`../step-07-teardown-cost-control/01-clean-k8s-and-terraform-destroy.md`](../step-07-teardown-cost-control/01-clean-k8s-and-terraform-destroy.md)

---

## 1. What You Need to Do

Verify `/health`, frontend HTML, and Target Groups (works immediately via `--resolve` even before DNS finishes propagating!):

```bash
ALB_DNS=$(kubectl get ingress voiceseek-ingress -n voiceseek-prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
ALB_IP=$(dig +short "$ALB_DNS" | head -n1)
curl -sS --resolve "voiceseek.shumon.site:443:${ALB_IP}" https://voiceseek.shumon.site/health; echo
curl -sSI --resolve "voiceseek.shumon.site:443:${ALB_IP}" https://voiceseek.shumon.site/ | head -n 10
```

*(Optional Phase 3 exploration: flip one toggle in `terraform.tfvars` — e.g. `enable_keda = true`, `enable_argo_rollouts = true`, `enable_argocd = true`, `enable_kyverno = true`, or `enable_observability = true` — and run `terraform apply`!)*

---

## 2. Why We Are Doing It

* Confirms TLS SNI, ACM cert, Host routing, RDS strict TLS, Valkey TLS, Go Dialer, and Next.js frontend end-to-end.

---

## 3. What Will Happen After Doing It

* `/health` returns `{"success":true,"data":{"status":"ok","db":"connected","redis":"connected","dialer":"connected"}}` and `/` returns **`HTTP/2 200`**!
