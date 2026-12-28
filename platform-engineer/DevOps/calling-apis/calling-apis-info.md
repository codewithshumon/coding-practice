# Calling APIs from Scripts (REST, Auth, Timeouts & Retries)

## Short Summary (TL;DR)
* **What it is:** Automating HTTP/REST integrations with GitHub, Slack, Jira, PagerDuty, Kubernetes, and cloud APIs from Bash (`curl` + `jq`) or Python (`requests`/`httpx`).
* **How it works:** Send authenticated HTTP requests (Bearer token/OAuth), inspect status codes (`2xx` vs `429`/`5xx`), enforce **timeouts**, paginate results, and retry transient failures with **exponential backoff**.
* **Real-world production use:** Triggering CI workflows, posting deploy notifications to Slack, opening incidents/Jira tickets, syncing inventory, and querying Prometheus/Grafana APIs.
* **Cost:** **`$0.00` (Free tools — depends on target API limits)**.

---

## 1. Why API Automation Matters
Modern platforms expose everything as REST/JSON APIs—automating them eliminates dashboard clicking and connects your entire DevOps toolchain.

---

## 2. How Does It Work?
1. **Always Set Timeouts:** Never run `requests.get(url)` without `timeout=(5, 30)` — a hung API can stall CI workers forever.
2. **Handle Rate Limits & Retries:** Retry only idempotent/transient errors (`429`, `502`, `503`, `504`) honoring `Retry-After` headers with exponential backoff + jitter.
3. **Pagination:** Follow cursor/next-link headers until exhausted—don't assume the first 100 items are all resources.
4. **Secret Safety:** Pass tokens via env vars/headers (never inline URL query strings or echoed logs).

---

## 3. How It Is Used in Real-World Production Apps
* **Curl Quick Pattern:** `curl -fsSL --retry 3 --max-time 10 -H "Authorization: Bearer $TOKEN" "$URL" | jq -r '.items[].name'`.

---

## 4. What Is the Cost?
* **`$0.00` (Free tooling)**.
