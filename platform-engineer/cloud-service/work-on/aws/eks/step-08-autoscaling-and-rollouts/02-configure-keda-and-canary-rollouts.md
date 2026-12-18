# EKS Step 8 — Mini-Step 8.2: Event-Driven Scaling (`KEDA`) & Canary Releases (`Argo Rollouts`)

**Folder:** `eks/step-08-autoscaling-and-rollouts/`  
**Cost:** **`$0.00`** extra software  
**Previous:** [`01-configure-hpa-and-pdb.md`](./01-configure-hpa-and-pdb.md)  
**Next:** [`../step-09-jenkins-cicd-and-gitops/01-choose-jenkins-host-and-install.md`](../step-09-jenkins-cicd-and-gitops/01-choose-jenkins-host-and-install.md)

---

## 1. Why KEDA for the Go Dialer (`BullMQ` / Valkey Queue)
* CPU utilization stays low while waiting on outbound SIP/Twilio calls, yet queue depth spikes instantly!
* **KEDA `ScaledObject`** watches Redis/Valkey queue length (`listLength`) and scales `voiceseek-dialer` proactively from `1 → 10` Pods before users wait.

## 2. Argo Rollouts (Optional Production Canary)
* Shifts traffic **`10% → 25% → 50% → 100%`** with automatic rollback if Prometheus reports ALB `5xx` error rate spikes!

---

## 3. Next Step — Replace CodePipeline with **Jenkins**!
Proceed to **[`../step-09-jenkins-cicd-and-gitops/01-choose-jenkins-host-and-install.md`](../step-09-jenkins-cicd-and-gitops/01-choose-jenkins-host-and-install.md)**.
