# systemd Services (`systemctl`, Units & Timers)

## Short Summary (TL;DR)
* **What it is:** The standard **init system and service manager** on modern Linux distributions (Ubuntu, Debian, RHEL, Amazon Linux) responsible for booting the OS and managing daemons as `PID 1`.
* **How it works:** Declarative **unit files** (`.service`, `.timer`, `.socket`, `.target`) under `/etc/systemd/system/` define dependencies, `ExecStart`, restart policies, resource cgroups, and sandboxing rules.
* **Real-world production use:** Running production apps, NGINX, Docker, node_exporter, and scheduled backup jobs with auto-restart on crash, boot persistence (`enable`), and hardened sandboxing.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Is `systemd`?
`systemd` replaces legacy SysV init scripts with parallel service startup, dependency ordering, automatic crash recovery, cgroup limits, and centralized logging via `journald`.

---

## 2. How Does It Work?
1. **Core Commands:** `systemctl start|stop|restart|reload|status <svc>`, `enable --now`, `disable`, `daemon-reload`, `list-units --type=service --failed`.
2. **Unit Anatomy:** `[Unit]` (`After=network.target`), `[Service]` (`User=`, `WorkingDirectory=`, `EnvironmentFile=`, `ExecStart=`, `Restart=on-failure`, `RestartSec=5`), `[Install]` (`WantedBy=multi-user.target`).
3. **Timers:** Replace fragile `cron` entries with `.timer` units for logging, missed-run catchup (`Persistent=true`), and randomized jitter.
4. **Hardening:** Add `NoNewPrivileges=true`, `ProtectSystem=strict`, `PrivateTmp=true`, `MemoryMax=512M`.

---

## 3. How It Is Used in Real-World Production Apps
* **EC2 / VM Deployments:** Package custom apps or agents as `.service` units with drop-in overrides (`systemctl edit <svc>`) and monitor failed units via Prometheus `node_exporter`.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
