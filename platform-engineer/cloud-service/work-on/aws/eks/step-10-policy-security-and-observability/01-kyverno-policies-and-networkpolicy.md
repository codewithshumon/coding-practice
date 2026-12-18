# EKS Step 10 — Mini-Step 10.1: Policy-as-Code (`Kyverno`) & Zero-Trust `NetworkPolicy`

**Folder:** `eks/step-10-policy-security-and-observability/`  
**Cost:** **`$0.00`** extra software  
**Previous:** [`../step-09-jenkins-cicd-and-gitops/04-wire-github-webhook-and-argocd-gitops.md`](../step-09-jenkins-cicd-and-gitops/04-wire-github-webhook-and-argocd-gitops.md)  
**Next:** [`02-prometheus-grafana-loki-and-alarms.md`](./02-prometheus-grafana-loki-and-alarms.md)

---

## 1. Kyverno Guardrails (Audit → Enforce)
* Block `:latest` tags; allow images **ONLY** from `043699392309.dkr.ecr.us-east-2.amazonaws.com/*`.
* Require `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, and explicit `resources.requests/limits`.
* *(Enterprise)* Verify **Cosign** image signatures signed by Jenkins KMS key!

## 2. Default-Deny `NetworkPolicy` (`voiceseek-prod`)
* Start with **Default-Deny All Ingress & Egress**, then explicitly allow:
  * DNS (`UDP/TCP 53`) → `kube-system` (`coredns`)
  * `voiceseek-frontend:3000` → `voiceseek-backend:4000` → `voiceseek-dialer:8080`
  * `backend` & `dialer` → RDS (`5432`), Valkey (`6379`), HTTPS (`443`)
* **Result:** Even if `frontend` is compromised, it **cannot open a socket to Postgres, Redis, or the Dialer**!

---

## 3. Next Step
Proceed to **[`02-prometheus-grafana-loki-and-alarms.md`](./02-prometheus-grafana-loki-and-alarms.md)**.
