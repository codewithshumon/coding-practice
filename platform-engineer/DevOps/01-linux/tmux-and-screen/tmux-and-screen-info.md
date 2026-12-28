# Terminal Multiplexers (`tmux` & `screen`)

## Short Summary (TL;DR)
* **What it is:** Terminal multiplexers that let you create **persistent shell sessions**, split panes, and manage multiple windows inside a single SSH connection.
* **How it works:** A background server owns the pseudo-terminals; if your Wi-Fi or SSH drops, processes keep running and you **reattach** later (`tmux attach`).
* **Real-world production use:** Running long DB migrations, large `rsync` transfers, live log tails across split panes, and remote maintenance safely without losing work on disconnects.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Are `tmux` and `screen`?
They decouple your running command lifecycle from your SSH network connection—a lifesaver during unstable connections or multi-hour operations.

---

## 2. How Does It Work?
1. **`tmux` Essentials (prefix `Ctrl+b`):**
   * `tmux new -s deploy` (start named session)
   * `Ctrl+b d` (detach without stopping job)
   * `tmux ls` / `tmux attach -t deploy` (list / reconnect)
   * `Ctrl+b %` (vertical split), `Ctrl+b "` (horizontal split), `Ctrl+b c` (new window)
2. **`screen` Essentials (prefix `Ctrl+a`):** `screen -S job`, `Ctrl+a d` (detach), `screen -r job` (reattach).
3. **Scrollback:** In `tmux`, enter copy mode with `Ctrl+b [` to search/scroll history.

---

## 3. How It Is Used in Real-World Production Apps
* **Safe Ops Rule:** Always start long-running SSH maintenance (`apt upgrade`, `pg_restore`, migrations) inside `tmux`—though prefer CI/CD jobs or K8s Jobs for repeatable workloads.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
