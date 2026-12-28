# YAML (Syntax, Gotchas, Validation & `yq`)

## Short Summary (TL;DR)
* **What it is:** The human-readable, indentation-sensitive data serialization format used across **Kubernetes, Helm, Docker Compose, GitHub Actions, GitLab CI, Ansible, and CloudFormation**.
* **How it works:** Represents mappings (`key: value`), sequences (`- item`), scalars, multiline blocks (`|` literal vs `>` folded), and reusable **anchors/aliases** (`&ref`, `*ref`, `<<: *ref`).
* **Real-world production use:** Defining every modern DevOps manifest/pipeline, validating schemas before deploy with `yamllint`/`kubeconform`, and editing YAML programmatically with **`yq`**.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Is YAML?
YAML is clean and readable compared to verbose JSON/XML—but strict about **spaces** (never tabs!) and subtle type coercion.

---

## 2. How Does It Work?
1. **Classic YAML Gotchas:**
   * **Tabs break parsing:** Always indent with **2 spaces**.
   * **Implicit booleans ("Norway problem"):** Unquoted `yes`, `no`, `on`, `off`, `NO` parse as booleans in YAML 1.1—quote strings like `"no"` or `"on:"` (GitHub Actions!).
   * **Leading zeros / versions:** Quote `"1.20"` or `"007"` so they stay strings, not floats/ints.
2. **Multiline Strings:** `|` keeps newlines (scripts/configs); `>` folds newlines into spaces.
3. **CLI Tooling:** **`yq`** (like `jq` for YAML), `yamllint` (style/syntax), `kubeconform` (K8s schema validation).

---

## 3. How It Is Used in Real-World Production Apps
* **CI Gate:** Run `yamllint` + schema validators on every PR before applying manifests via Argo CD or GitHub Actions.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
