# JSON Processing with `jq` (Filtering, Mapping & Transforming)

## Short Summary (TL;DR)
* **What it is:** A lightweight, blazing-fast command-line **JSON processor**—essentially `awk`/`sed` purpose-built for structured JSON data.
* **How it works:** Applies filter expressions (`.items[] | select(.status=="Ready") | .name`) to parse, query, reshape, and construct valid JSON safely.
* **Real-world production use:** Parsing `aws` CLI, `kubectl -o json`, Terraform outputs (`terraform show -json`), GitHub API responses, and structured JSON app logs in CI/CD scripts.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Is `jq`?
Regex breaks on nested JSON, quotes, and reordering; `jq` parses true JSON reliably so automation scripts never silently misread API responses.

---

## 2. How Does It Work?
1. **Everyday `jq` Recipes:**
   * Pretty-print: `echo '{"a":1}' | jq .`
   * Raw string (no quotes): `jq -r '.metadata.name'`
   * Filter list: `jq -r '.Reservations[].Instances[] | select(.State.Name=="running") | [.InstanceId, .PrivateIpAddress] | @tsv'`
   * Safely build JSON in scripts: `jq -n --arg env "$ENV" --arg sha "$SHA" '{env: $env, sha: $sha}'` (prevents JSON injection!).
2. **Exit Status Flag:** `jq -e '.ok == true'` exits non-zero if false/null — great for CI assertions.

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes & AWS Pipelines:** Combine `aws ... --output json | jq` and `kubectl get ... -o json | jq` for exact, scriptable queries without flaky column parsing.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
