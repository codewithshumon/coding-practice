# Kubernetes Volumes, PVs, PVCs & StorageClasses

## Short Summary (TL;DR)
* **What it is:** Kubernetes' decoupled persistent storage layer allowing stateful Pods (DBs, Prometheus, Kafka) to keep data safely across restarts and rescheduling.
* **How it works:** Apps declare a **`PersistentVolumeClaim` (PVC)** requesting size + access mode; a **`StorageClass`** (CSI driver like AWS EBS `gp3` or EFS) dynamically provisions a **`PersistentVolume` (PV)** and mounts it.
* **Real-world production use:** Mounting encrypted `gp3` EBS volumes (`ReadWriteOnce`) for StatefulSets/Prometheus or shared EFS volumes (`ReadWriteMany`) for multi-Pod media/uploads.
* **Cost:** **K8s storage APIs are `$0.00`**; AWS EBS `gp3` costs **`$0.08/GB-month`**.

---

## 1. Why PVs & PVCs Are Separate
PVCs let developers request *"20Gi of fast storage"* without hardcoding AWS EBS volume IDs or NFS server IPs inside app manifests.

---

## 2. How Does It Work?
1. **Access Modes:** **`RWO`** (`ReadWriteOnce` — single node, e.g., EBS), **`RWX`** (`ReadWriteMany` — multi-node shared, e.g., EFS/NFS), `ROX` (`ReadOnlyMany`).
2. **Reclaim Policy:** Set **`Retain`** (never `Delete`!) on production DB StorageClasses so accidentally deleting a PVC never wipes live customer data.
3. **WaitForFirstConsumer:** Always use `volumeBindingMode: WaitForFirstConsumer` so EBS volumes are created in the **same AZ** where the Pod gets scheduled!
4. **Ephemeral Scratch:** Use `emptyDir` (RAM `medium: Memory` or disk) for `/tmp` caches in read-only containers.

---

## 3. How It Is Used in Real-World Production Apps
* **Volume Expansion:** Enable `allowVolumeExpansion: true` on `gp3` StorageClasses so PVCs grow online simply by bumping `spec.resources.requests.storage`.

---

## 4. What Is the Cost?
* **AWS EBS `gp3`:** `$0.08/GB-month` (cheaper & faster than legacy `gp2`!).
