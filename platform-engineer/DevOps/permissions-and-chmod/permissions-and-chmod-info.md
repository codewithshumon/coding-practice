# Linux Permissions & `chmod` (Users, Modes & Ownership)

## Short Summary (TL;DR)
* **What it is:** Linux's discretionary access control model governing who can **read (`r=4`), write (`w=2`), or execute (`x=1`)** files and directories.
* **How it works:** Every inode stores an owner (`u`), group (`g`), others (`o`), mode bits (`chmod 750`), ownership (`chown user:group`), default mask (`umask`), and special bits (**SUID**, **SGID**, **Sticky Bit**).
* **Real-world production use:** Locking SSH keys (`chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys`), protecting `.env`/TLS private keys (`600`), and granting non-root app users access to runtime directories.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are Linux Permissions?
Permissions prevent accidental edits, unauthorized reads of secrets, and privilege escalation by enforcing least-privilege file access at the kernel level.

---

## 2. How Does It Work?
1. **Octal & Symbolic Modes:** `r=4, w=2, x=1`. Common examples: `644` (readable config), `600` (private keys/secrets), `755` (executables/public dirs), `750` (owner + group dirs).
2. **Ownership:** `chown -R appuser:appgroup /opt/app` changes owner and group; `ls -la` inspects mode bits and owners.
3. **Special Bits:** **SUID** (`4755`, run as file owner), **SGID** (`2775`, inherit group on new files), **Sticky Bit** (`1777` on `/tmp`, only owner can delete own file).
4. **Directories vs Files:** On directories, `x` means *traverse/enter* and `w` lets you create/delete entries inside.

---

## 3. How It Is Used in Real-World Production Apps
* **Least-Privilege Hardening:** Container images and systemd services run as dedicated non-root users with read-only configs and writable data/log directories only.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
