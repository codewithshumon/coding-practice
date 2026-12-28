# Archives & Compression (`tar`, `gzip`, `zstd`, `xz` & `zip`)

## Short Summary (TL;DR)
* **What it is:** Tools for bundling multiple files/directories into one archive (preserving permissions/symlinks) and compressing bytes for backups, transfers, and artifacts.
* **How it works:** **`tar`** creates the archive (uncompressed `.tar`), then pipes through a compressor: **`gzip` (`.tar.gz`)** for speed/compatibility, **`zstd` (`.tar.zst`)** for fast high-ratio modern compression, or **`xz` (`.tar.xz`)** for smallest size.
* **Real-world production use:** Packaging build artifacts, compressing log archives, shipping backups to S3, and streaming backups over SSH without writing temp files to disk.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Are Archives & Compression?
Archiving (*combining files*) and compression (*shrinking size*) are separate steps on Linux—combining them efficiently saves storage, transfer time, and egress costs.

---

## 2. How Does It Work?
1. **Common `tar` Commands:**
   * Create: `tar -czf backup.tar.gz /etc/nginx` (`-c` create, `-z` gzip, `-f` file)
   * Extract: `tar -xzf backup.tar.gz -C /restore/`
   * List without extracting: `tar -tzf backup.tar.gz`
   * Modern fast compression: `tar --zstd -cf backup.tar.zst data/`
2. **Cross-Platform:** `zip -r app.zip dist/` and `unzip app.zip`.
3. **Tradeoffs:** `zstd` offers much faster decompression and better ratios than `gzip`; `xz` gives tiny archives but high CPU/RAM during compression.

---

## 3. How It Is Used in Real-World Production Apps
* **Stream Directly:** `tar -czf - /data | aws s3 cp - s3://bucket/data.tar.gz` avoids filling local disk during backups.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
