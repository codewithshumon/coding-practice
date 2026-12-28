# Terraform State Locking (Preventing Concurrent State Corruption)

## Short Summary (TL;DR)
* **What it is:** A distributed mutex lock acquired automatically before every `terraform plan`/`apply` write so **two engineers or CI runs can never modify the same state file simultaneously**.
* **How it works:** On AWS S3, use either modern **native S3 lockfile (`use_lockfile = true`, Terraform ≥ 1.10 / OpenTofu ≥ 1.10)** or legacy **DynamoDB lock table** (`LockID` partition key).
* **Real-world production use:** Guaranteeing safe parallel PR pipelines where concurrent merges queue cleanly instead of creating duplicate VPCs or corrupting `terraform.tfstate`.
* **Cost:** **Native S3 `use_lockfile` is practically `$0.00`**; legacy DynamoDB `PAY_PER_REQUEST` fits in the free tier (<$0.01/mo).

---

## 1. What Happens Without State Locking?
If CI Job A and Engineer B run `apply` at the same second, whoever finishes last **silently overwrites** the other's resources in `tfstate`—leaving orphaned, untracked cloud infra and massive drift!

---

## 2. How Does It Work?
1. **Modern vs Legacy AWS Locking:**
   * **Terraform ≥ 1.10:** Set `use_lockfile = true` directly in `backend "s3"` (creates `.tflock` via conditional S3 writes — no DynamoDB table needed!).
   * **Older Terraform:** Set `dynamodb_table = "tfstate-locks"` (`PAY_PER_REQUEST`, hash key `LockID` string).
2. **Stuck Lock Recovery:** If a runner crashes mid-apply leaving a stale lock, **confirm nobody else is actually running**, then run **`terraform force-unlock <LOCK_ID>`** carefully.

---

## 3. How It Is Used in Real-World Production Apps
* **CI Concurrency Guard:** Also add GitHub Actions `concurrency: { group: tf-prod, cancel-in-progress: false }` so runs wait cleanly instead of canceling mid-apply!

---

## 4. What Is the Cost?
* **`$0.00` (Free tier / negligible S3 PUTs)**.
