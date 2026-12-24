# Amazon EKS + RDS PostgreSQL TLS (`self-signed certificate in certificate chain`) & `NODE_EXTRA_CA_CERTS` Q&A

**Services:** Amazon RDS (`PostgreSQL 16`), Amazon EKS (`v1.37`), Node.js / Prisma (`@prisma/adapter-pg`), Kubernetes `ConfigMap` & Strategic Merge Patch, AWS RDS Trust Store  
**Topic:** Why `sslmode=require` Triggers `TlsConnectionError` on Alpine Containers, Part-by-Part Breakdown of Mounting AWS's Official `us-east-2-bundle.pem` via `ConfigMap` + `NODE_EXTRA_CA_CERTS`, and `sslmode=require` vs `sslmode=no-verify` vs Full CA Trust in Production

---

## Q1: Why did Prisma (`@prisma/adapter-pg`) fail with `self-signed certificate in certificate chain` even though `prisma.service.ts` had `rejectUnauthorized: false`?

### Short Summary

In **`node-postgres` (`pg` v8.13+)**, putting **`?sslmode=require`** directly in the `DATABASE_URL` query string **overrides** any JavaScript `ssl: { rejectUnauthorized: false }` option and forces **strict TLS certificate chain verification**. Because Amazon RDS signs its certificates with AWS's own private CA (**`rds-ca-rsa2048-g1`**), which is **not** shipped in minimal Alpine Linux images, Node.js rejects the RDS certificate chain until you trust AWS's official CA bundle.

---

### Detailed Explanation

#### What Actually Worked vs. Where It Stopped

```text
Backend Pod (voiceseek-prod)
   └──► VPC private network & Route Table        ✅ REACHED RDS!
   └──► Security Group (port 5432 allowed)       ✅ CONNECTED!
   └──► TLS Handshake with RDS (us-east-2)       ❌ STOPPED HERE!
           └── Node.js doesn't trust AWS's RDS Root CA inside Alpine!
```

* **`redis: connected`** & **`dialer: connected`** — Valkey and Go Dialer worked immediately.
* **`db: disconnected`** — ONLY failed because Alpine's `/etc/ssl/certs/ca-certificates.crt` didn't contain AWS's **`us-east-2-bundle.pem`**.

#### Comparing the 3 Ways to Fix It

| Approach | Encrypted? | Verifies RDS Identity (MITM-safe)? | Rebuild Image? | Production Recommended? |
|---|---|---|---|---|
| **1. Mount AWS `us-east-2-bundle.pem` + `NODE_EXTRA_CA_CERTS`** | **Yes (TLS)** | **Yes (Strict CA verification!)** | **No** | **Yes (Best Practice!)** |
| **2. Change URL to `?sslmode=no-verify`** | Yes (TLS) | No (skips CA check) | No | Acceptable in dev/lab only |
| **3. Remove `?sslmode=require` (rely on `rejectUnauthorized: false`)** | Yes (TLS) | No (skips CA check) | No | Acceptable in dev/lab only |

---

## Q2: What does Step 1 (downloading `us-east-2-bundle.pem` into a Kubernetes `ConfigMap`) do part by part?

### Short Summary

It downloads AWS's official **public** RDS TLS root/intermediate certificate bundle for Ohio (`us-east-2`), saves it as a Kubernetes **`ConfigMap`** named `rds-ca-bundle` inside `voiceseek-prod`, and deletes the temporary local file.

---

### Detailed Explanation

```bash
curl -fsSL https://truststore.pki.rds.amazonaws.com/us-east-2/us-east-2-bundle.pem -o /tmp/us-east-2-bundle.pem
kubectl create configmap rds-ca-bundle -n voiceseek-prod \
  --from-file=us-east-2-bundle.pem=/tmp/us-east-2-bundle.pem \
  --dry-run=client -o yaml | kubectl apply -f -
rm -f /tmp/us-east-2-bundle.pem
```

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`curl -fsSL ... -o /tmp/...`** | **`-f`** fail on HTTP error, **`-s`** silent, **`-S`** show errors, **`-L`** follow redirects, **`-o`** save to file. | Fetches AWS's official **regional** RDS CA bundle (`us-east-2`). It's **public** (not a secret!), so `ConfigMap` is the right resource (not `Secret`). |
| **`kubectl create configmap rds-ca-bundle`** | Builds a `ConfigMap` holding the PEM certificate file. | Decouples CA certificates from Docker images — when AWS rotates RDS CAs, you update **1 ConfigMap** instead of rebuilding every container image! |
| **`--from-file=us-east-2-bundle.pem=/tmp/...`** | Sets the ConfigMap key to `us-east-2-bundle.pem` with the file's contents. | When mounted at `/etc/ssl/rds`, the Pod sees `/etc/ssl/rds/us-east-2-bundle.pem`! |
| **`--dry-run=client -o yaml \| kubectl apply -f -`** | Standard **idempotent** create-or-update pattern in Kubernetes. | Safe to re-run anytime (never throws `"AlreadyExists"`!). |
| **`rm -f /tmp/us-east-2-bundle.pem`** | Cleans up the temporary file on your laptop. | Keeps `/tmp` tidy. |

### Common Gotchas & Interview Takeaways

* **Use `global-bundle.pem` if multi-region:** AWS provides per-region bundles (`us-east-2-bundle.pem`, smaller and faster) and a global bundle (`global-bundle.pem`) if your app connects to RDS instances across multiple regions.
* **`ConfigMap` vs `Secret`:** Root CA certificates are **public trust anchors** — storing them in a `ConfigMap` (not `Secret`) is clean, standard Kubernetes practice.

---

## Q3: What does `kubectl patch deployment backend -n voiceseek-prod --type=strategic -p '...'` do?

### Short Summary

It performs a **strategic merge patch** on the `backend` Deployment to: (1) declare the `rds-ca` volume backed by `ConfigMap/rds-ca-bundle`, (2) mount it read-only at `/etc/ssl/rds`, and (3) set **`NODE_EXTRA_CA_CERTS=/etc/ssl/rds/us-east-2-bundle.pem`**. Kubernetes then automatically triggers a **zero-downtime rolling update** of `backend`!

---

### Detailed Explanation

| Field / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`--type=strategic`** | Kubernetes **Strategic Merge Patch** (default for built-in types like `Deployment`). | Merges `containers` **by `name: backend`**, `env` **by `name`**, and `volumes` **by `name`** — so it **appends** `NODE_EXTRA_CA_CERTS` and `rds-ca` **without wiping out** existing `env`, `envFrom`, or probes! |
| **`volumes: [{ name: "rds-ca", configMap: { name: "rds-ca-bundle" } }]`** | Exposes the `ConfigMap` as a Pod volume. | Makes the certificate available inside the Pod filesystem. |
| **`volumeMounts: [{ mountPath: "/etc/ssl/rds", readOnly: true }]`** | Mounts the CA cert **read-only** at `/etc/ssl/rds/us-east-2-bundle.pem`. | `readOnly: true` follows least-privilege hardening — the app can read the CA, never modify it. |
| **`NODE_EXTRA_CA_CERTS`** | Built-in **Node.js** environment variable pointing to an extra PEM file. | **Appends** AWS's RDS CA to Node's default root store **without replacing** public CAs (so HTTPS calls to OpenAI, Stripe, Twilio, and AWS APIs continue working!). |

### Common Gotchas & Interview Takeaways

* **Don't forget to sync back to Git (`deploy/eks/01-workloads.yaml`)!** `kubectl patch` fixes the live cluster immediately, **but** the next Jenkins build running `kubectl apply -f deploy/eks/01-workloads.yaml` would overwrite the patch unless you add the same `ConfigMap` volume + `NODE_EXTRA_CA_CERTS` env var to your repo manifest!
* **Same trick for Prisma migration Jobs:** Mount the exact same `rds-ca-bundle` `ConfigMap` + `NODE_EXTRA_CA_CERTS` into your one-off `prisma migrate deploy` Job so migrations connect to RDS over strict TLS too.
* **Bonus tip — `--type=json` vs `--type=strategic`:** Never use `--type=merge` (plain JSON merge patch) to add an env var on a Deployment — plain merge replaces the **entire array**, accidentally deleting your other `env` variables! Always prefer `--type=strategic` (or declarative YAML in Git).
