# Velero (Kubernetes Backup, Restore & Cluster Migration)

## Short Summary (TL;DR)
* **What it is:** The standard open-source **Kubernetes backup, disaster recovery, and cluster-migration tool**—backs up both **cluster YAML resources (`etcd` state)** and **PersistentVolumeClaim (PVC) disk snapshots** to S3/GCS/Azure Blob.
* **How it works:** Runs as a controller in Kubernetes (`velero` namespace), snapshots CSI PersistentVolumes (EBS, Azure Disk, GCE PD) and exports all Deployments, Secrets, Services, and CRDs into versioned tarballs in **S3 / GCS / Blob Storage** on a cron schedule.
* **Real-world production use:** Recovers accidentally deleted namespaces (`kubectl delete ns prod`), restores stateful Pods/PVCs (Prometheus, Grafana, Vault, RabbitMQ), and enables **zero-downtime Blue/Green Kubernetes cluster upgrades** (backup old cluster $\rightarrow$ restore into new K8s 1.32 cluster!).
* **Cost:** **`$0.00` (100% Free & Open Source, Apache-2.0)**; pay only for tiny S3 storage (`~$0.023/GB-mo`) + EBS/Cloud disk snapshots (`~$0.05/GB-mo`).

---

## 1. Why GitOps Alone Isn't Enough for K8s Backups
Argo CD restores stateless manifests from Git, **but Git does NOT store PersistentVolumes** (Prometheus TSDB, RabbitMQ queues, Vault data) or dynamically generated Secrets/CRDs. **Velero** backs up the live cluster state + disks together.

---

## 2. How Does It Work?
1. **Scheduled Backups:** `velero schedule create daily-prod --schedule="0 2 * * *" --include-namespaces prod,monitoring`.
2. **Cross-Region DR:** Store Velero's S3 bucket in a secondary DR region (e.g., `us-west-2`) with Versioning + Object Lock.

---

## 3. How It Is Used in Real-World Production Apps
* **Blue/Green K8s Upgrades & DR Drills:** Platform teams regularly test `velero restore` into an ephemeral `staging` cluster to verify actual Recovery Time Objective (RTO).

---

## 4. What Is the Cost?
* **Velero:** **`$0.00` (Free & Open Source)** + S3/snapshot storage.
