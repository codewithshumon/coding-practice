# Mounting Disks & Filesystems (`lsblk`, `mkfs`, `mount` & `/etc/fstab`)

## Short Summary (TL;DR)
* **What it is:** Attaching raw block devices (AWS EBS volumes, NVMe SSDs, NFS/EFS shares) onto Linux directory mount points so apps can read and write persistent data.
* **How it works:** Discover device (`lsblk`), format once if empty (`mkfs.ext4` or `mkfs.xfs`), mount at a directory (`mount`), and persist across reboots using **UUID** in **`/etc/fstab`**.
* **Real-world production use:** Mounting dedicated EBS volumes for PostgreSQL/Prometheus data directories, attaching NFS/EFS shared storage, and expanding volumes online with `growpart` + `resize2fs`/`xfs_growfs`.
* **Cost:** **Linux tools are `$0.00` (Free)**; cloud block/NFS volumes (EBS/EFS) are billed per GB-month.

---

## 1. What Is Mounting Disks?
A newly attached disk is just raw bytes until you create a filesystem (optional partition) and attach it to a directory path in the Linux tree.

---

## 2. How Does It Work?
1. **Format & Mount:** `lsblk -f` (check if empty — **never format a disk with data!**) → `sudo mkfs.xfs /dev/nvme1n1` → `sudo mkdir -p /data && sudo mount /dev/nvme1n1 /data`.
2. **Persist in `/etc/fstab`:** Use `UUID=<uuid> /data xfs defaults,nofail 0 2` (always add `nofail` on non-root disks so a detached volume never prevents boot).
3. **Validate Before Reboot:** Always run **`sudo mount -a`** — a broken `/etc/fstab` can drop a server into emergency mode on reboot.
4. **Online Resize:** After growing an EBS volume, run `growpart` (if partitioned) and `resize2fs` (`ext4`) or `xfs_growfs` (`xfs`).

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Init / Terraform:** Automate formatting (only if `blkid` is empty) and `fstab` registration via cloud-init user data.

---

## 4. What Is the Cost?
* **Tools:** **`$0.00` (Free)**; pay only for underlying EBS/disk/NFS storage.
