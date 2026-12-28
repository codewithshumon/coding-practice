# Text Processing with `grep`, `awk` and `sed`

## Short Summary (TL;DR)
* **What it is:** The classic Unix trio for searching, filtering, extracting columns, and transforming text streams and log files directly from the terminal or scripts.
* **How it works:** **`grep`** searches/filters matching lines; **`awk`** splits lines into fields/columns and computes summaries; **`sed`** performs pattern-based search, replace, delete, and inline edits.
* **Real-world production use:** Instant log triage during outages (counting HTTP 500s per IP, extracting error timestamps, redacting secrets) and quick config templating in CI/CD scripts.
* **Cost:** **`$0.00` (Free — built into Unix/Linux)**.

---

## 1. What Are `grep`, `awk`, and `sed`?
When logs are gigabytes large or you have no GUI, these streaming tools process line by line in constant memory at extreme speed.

---

## 2. How Does It Work?
1. **`grep` (Filter):** `grep -rnE "ERROR|FATAL" /var/log/app/` (`-r` recursive, `-n` line numbers, `-i` ignore case, `-E` extended regex, `-v` invert match, `-C 3` context lines).
2. **`awk` (Columns & Math):** `awk '$9 == 500 {print $1}' access.log | sort | uniq -c | sort -nr | head` extracts client IPs returning 500s; supports `-F:` custom delimiters and `BEGIN`/`END` blocks.
3. **`sed` (Transform):** `sed -i 's/debug=true/debug=false/g' app.conf` (in-place substitute), `sed -n '10,40p' file` (print line range).

---

## 3. How It Is Used in Real-World Production Apps
* **Fast Incident Triage:** Combine `grep | awk | sort | uniq -c` over SSH/SSM when shipping tools or dashboards are lagging during a spike.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
