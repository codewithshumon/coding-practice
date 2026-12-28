# SSH & Keys (Public-Key Auth, Hardening & Tunneling)

## Short Summary (TL;DR)
* **What it is:** **Secure Shell (SSH)** provides encrypted remote terminal access, file transfers (`scp`/`rsync`/`sftp`), and secure port forwarding over TCP port 22.
* **How it works:** Asymmetric key pairs (`ed25519` recommended) authenticate via challenge-response: the **public key** lives in `~/.ssh/authorized_keys` on the server while the **private key** stays on your machine (or `ssh-agent`).
* **Real-world production use:** Bastion/Jump host access (`ProxyJump`), SSH config aliases (`~/.ssh/config`), secure Git pulls, port forwarding to private DBs, and hardening servers by disabling passwords & root login.
* **Cost:** **`$0.00` (Free — OpenSSH is built into Linux/macOS/Windows)**.

---

## 1. What Is SSH & Key-Based Auth?
SSH replaces insecure plaintext protocols (Telnet/FTP) with encrypted sessions and cryptographic identity verification.

---

## 2. How Does It Work?
1. **Generate & Copy Keys:** `ssh-keygen -t ed25519 -C "user@host"` and `ssh-copy-id user@server`.
2. **Client Config (`~/.ssh/config`):** Define `Host`, `HostName`, `User`, `IdentityFile`, and `ProxyJump` shortcuts.
3. **Tunneling:** Local (`ssh -L 5432:db-internal:5432 bastion`) accesses internal services; Dynamic (`-D 1080`) acts as a SOCKS proxy.
4. **Server Hardening (`/etc/ssh/sshd_config`):** Set `PasswordAuthentication no`, `PermitRootLogin no`, restrict `AllowUsers`, and run `fail2ban`.

---

## 3. How It Is Used in Real-World Production Apps
* **Modern Trend — Zero SSH:** For AWS/cloud fleets, prefer **SSM Session Manager** or short-lived **SSH certificates** (Vault/Teleport) over static long-lived SSH keys on port 22.

---

## 4. What Is the Cost?
* **`$0.00` (Free — OpenSSH)**.
