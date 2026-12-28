# `kubectl` (Kubernetes CLI Power Usage & Triage)

## Short Summary (TL;DR)
* **What it is:** The official command-line client for interacting with the Kubernetes API server—creating, inspecting, debugging, scaling, and managing cluster resources.
* **How it works:** Reads cluster auth/context from **`~/.kube/config`** (`KUBECONFIG`) and sends REST calls to the API server (`get`, `describe`, `logs`, `exec`, `apply`, `diff`, `rollout`, `port-forward`).
* **Real-world production use:** Daily cluster inspection, live log tailing, `kubectl diff` previews, ephemeral debugging, and pairing with **`k9s`**, **`kubectx`/`kubens`**, and `jq`.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. Essential `kubectl` Daily Commands
Mastering 12 commands + `-o yaml` / `-o wide` / `--dry-run=client -o yaml` makes managing clusters effortless.

---

## 2. How Does It Work?
1. **Inspect & Debug:**
   * `kubectl get pods -A` / `-o wide` (all namespaces / node IPs)
   * `kubectl describe pod <pod>` (**always read `Events:` at bottom!**)
   * `kubectl logs -f <pod> -c <container> --previous` (`--previous` shows crash logs!)
   * `kubectl get events --sort-by='.lastTimestamp'`
   * `kubectl top pods` / `top nodes` (live CPU/RAM via `metrics-server`)
2. **Safe Editing & Verification:** `kubectl diff -f app.yaml`, `kubectl port-forward svc/grafana 3000:80`, `kubectl auth can-i delete pods --as=dev`.
3. **Avoid Prod Accidents:** Set `kubectx` + shell prompt showing cluster name & namespace!

---

## 3. How It Is Used in Real-World Production Apps
* **Read-Only Prod Habit:** Changes flow through GitOps (Argo CD / Flux) and CI; engineers keep read-only `kubectl` + `k9s` access for observability.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
