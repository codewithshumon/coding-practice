# Kyverno & OPA Gatekeeper (Kubernetes Policy as Code)

## Short Summary (TL;DR)
* **What they are:** Kubernetes-native **Policy-as-Code admission controllers**—automatically **validate, mutate, or generate** Kubernetes resources before they are saved to `etcd`.
* **How they work:** Run as Validating/Mutating Admission Webhooks in Kubernetes; whenever someone runs `kubectl apply` or Argo CD syncs a manifest, **Kyverno** (YAML-native) or **OPA Gatekeeper** (Rego) checks org-wide rules and blocks (`Enforce`) or reports (`Audit`) violations.
* **Real-world production use:** Blocks `:latest` image tags, requires `resources.requests/limits` and `runAsNonRoot: true`, **verifies Cosign image signatures**, and auto-generates default `NetworkPolicy` / `LimitRange` in every new namespace.
* **Cost:** **`$0.00` (100% Free & Open Source, CNCF)**; prevents costly security breaches and misconfigurations across multi-team clusters.

---

## 1. Kyverno vs. OPA Gatekeeper
* **Kyverno:** Policies are written in clean **Kubernetes YAML** (no new language to learn!) and can **mutate** & **generate** resources (e.g., auto-create a `NetworkPolicy` whenever a team creates a new `Namespace`).
* **OPA Gatekeeper:** Uses **Rego** policy language (great if your org already shares Rego across Terraform/APIs/Kubernetes).

---

## 2. How Does It Work?
1. **Admission Modes:** Start new policies in **`Audit`** mode (logs violations in `PolicyReport` without breaking deploys), then flip to **`Enforce`** (hard-blocks non-compliant Pods).
2. **Supply-Chain Guardrail:** `verifyImages` policy checks **Sigstore Cosign** signatures so unsigned or tampered Docker images can never run in `prod`.

---

## 3. How It Is Used in Real-World Production Apps
* **Multi-Team Guardrails:** Staff/Platform engineers apply `ClusterPolicy` rules once so 50 developers can deploy freely via GitOps while staying 100% compliant.

---

## 4. What Is the Cost?
* **Kyverno / OPA Gatekeeper:** **`$0.00` (Free & Open Source)**.
