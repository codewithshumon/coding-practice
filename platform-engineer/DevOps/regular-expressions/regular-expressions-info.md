# Regular Expressions (Regex Patterns for Logs, CI & Configs)

## Short Summary (TL;DR)
* **What it is:** A concise pattern-matching language used across `grep -E`, `sed`, `awk`, Python `re`, Prometheus/PromQL, Loki, NGINX, and CI rules to search, validate, and extract text.
* **How it works:** Combines anchors (`^`, `$`), character classes (`[0-9]`, `\d`, `\w`), quantifiers (`*`, `+`, `?`, `{n,m}`), alternation (`|`), and capturing groups (`(...)`).
* **Real-world production use:** Filtering log patterns, matching Git release tags (`^v[0-9]+\.[0-9]+\.[0-9]+$`), NGINX regex routes, Loki/Promtail label extraction, and secret-scanning rules.
* **Cost:** **`$0.00` (Free — built into tools/languages)**.

---

## 1. What Are Regular Expressions?
Regex lets you describe *patterns* (like any IPv4, UUID, ISO timestamp, or semantic version) instead of exact literal strings.

---

## 2. How Does It Work?
1. **Core Building Blocks:** `.` (any char), `^` (start), `$` (end), `\d` (digit), `\s` (whitespace), `[a-z]` (range), `[^/]` (negated), `?` (0 or 1), `*` (0+), `+` (1+), `|` (OR).
2. **Flavors Matter:** POSIX BRE (`grep`), ERE (`grep -E`), PCRE (`grep -P` / Python / Go RE2). Go/Prometheus/Loki use **RE2** (linear time, prevents catastrophic backtracking).
3. **Watch ReDoS:** Nested quantifiers like `(a+)+$` can hang CPUs on adversarial input—prefer simple anchored patterns.

---

## 3. How It Is Used in Real-World Production Apps
* **CI Branch/Tag Triggers:** Gate production releases strictly on semver tags via `^v\d+\.\d+\.\d+$` and scrub tokens/emails in log pipelines.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
