# Rollbacks (Fast Recovery, Immutable Tags & Database Safety)

## Short Summary (TL;DR)
* **What it is:** Rapidly returning a broken production deployment to the **last known-good immutable version** to stop user impact first—debugging root cause calmly afterward.
* **How it works:** Re-point traffic (Blue/Green flip, Canary abort), revert the K8s Deployment (`kubectl rollout undo`), or **`git revert`** the commit in GitOps (Argo CD auto-syncs the old SHA tag).
* **Real-world production use:** Shrinking MTTR (Mean Time to Recovery) from 45 minutes ("roll forward panic fix") down to **under 2 minutes**.
* **Cost:** **`$0.00` (Free — operational capability)**.

---

## 1. Golden Rule: Roll Back First, Debug Second
When a fresh deploy spikes 500s, don't spend 20 minutes guessing in logs while customers suffer—**roll back immediately**, verify metrics recover, then investigate the isolated failure.

---

## 2. How Does It Work?
1. **By Platform:**
   * **Kubernetes:** `kubectl rollout undo deploy/api` (uses preserved previous ReplicaSet).
   * **GitOps (Argo CD):** `git revert <commit>` and push (preserves clean audit history!).
   * **ECS / ALB:** Shift target group weight back to previous task definition revision.
   * **Docker:** Redeploy prior immutable `:sha-<prev>` tag (impossible if you used `:latest`!).
2. **Database Migrations (Hardest Part!):** Avoid destructive rollbacks—use **Expand & Contract**:
   * Deploy 1: Add nullable new column (app writes both).
   * Backfill data.
   * Deploy 2: Switch reads to new column.
   * Deploy 3 (later!): Drop old column.

---

## 3. How It Is Used in Real-World Production Apps
* **Practice Rollbacks:** Test rollbacks regularly in staging (and keep previous image tags in ECR!) so they work reliably during real outages.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
