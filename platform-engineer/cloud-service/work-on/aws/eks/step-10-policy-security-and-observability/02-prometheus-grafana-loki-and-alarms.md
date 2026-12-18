# EKS Step 10 — Mini-Step 10.2: Prometheus, Grafana, Loki & CloudWatch Alarms

**Folder:** `eks/step-10-policy-security-and-observability/`  
**Cost:** Open-source Helm stack = **`$0.00`** software (uses EBS `gp3` PVC `~$1–$2/mo` prorated)  
**Previous:** [`01-kyverno-policies-and-networkpolicy.md`](./01-kyverno-policies-and-networkpolicy.md)  
**Next:** [`../step-11-upgrades-dr-terraform-and-teardown/01-eks-terraform-blueprint-and-finops.md`](../step-11-upgrades-dr-terraform-and-teardown/01-eks-terraform-blueprint-and-finops.md)

---

## 1. Install `kube-prometheus-stack` (Prometheus + Grafana + Alertmanager)
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace --wait
```
* **Logs:** Fluent Bit DaemonSet → **Grafana Loki** (backed by S3 — far cheaper than CloudWatch at high volume!).
* **CloudWatch Alarms → SNS (`voiceseek-billing-alerts`):** Alert on ALB `HTTPCode_ELB_5XX_Count > 5` and Target Group `UnHealthyHostCount > 0`!

## 2. Access Grafana Privately
```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3001:80
```

---

## 3. Next Step
Proceed to **[`../step-11-upgrades-dr-terraform-and-teardown/01-eks-terraform-blueprint-and-finops.md`](../step-11-upgrades-dr-terraform-and-teardown/01-eks-terraform-blueprint-and-finops.md)**.
