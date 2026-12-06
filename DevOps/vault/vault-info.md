# HashiCorp Vault (Enterprise Secrets & Dynamic Credentials)

## Short Summary (TL;DR)
* **What it is:** HashiCorp's multi-cloud **secrets management and encryption engine**—stores static secrets, generates **short-lived dynamic database/cloud credentials** on demand, and provides Encryption-as-a-Service.
* **How it works:** Applications authenticate via Kubernetes ServiceAccount JWT (or AWS/GCP IAM), and Vault dynamically creates a temporary PostgreSQL user/password valid for 1 hour—automatically revoking it when the Pod terminates.
* **Real-world production use:** Multi-cloud/hybrid enterprises (EKS + on-prem + GCP) needing dynamic PostgreSQL/Redis/AWS credentials, centralized PKI, and audit logging across clouds.
* **Cost:** **Vault Community / OpenBao is `$0.00` (Free)** (self-hosted on K8s/VMs); **HCP Vault Dedicated** starts around `~$0.03–$0.50+/hr` (`~$22–$360+/mo`).

---

## 1. What Is HashiCorp Vault?
**Vault** goes beyond static key-value secrets: its superpower is **Dynamic Secrets** (every Pod gets its own unique, short-lived DB username/password instead of sharing one static `postgres` password).

---

## 2. How Does It Work?
1. **Auth Methods:** Kubernetes Auth (`ServiceAccount` JWT), OIDC, AWS IAM.
2. **Secret Engines:** `KV v2` (static), `Database` (dynamic Postgres/MySQL creds), `PKI` (internal mTLS certs), `Transit` (Encryption-as-a-Service).
3. **Vault Agent Injector / ESO:** Mounts secrets directly into Pod memory (`tmpfs`) or syncs via External Secrets Operator.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero Shared Passwords:** If a Pod is compromised, its temporary DB user expires in 1 hour and can be revoked immediately without rotating passwords for other Pods.

---

## 4. What Is the Cost?
* **Self-Hosted Vault OSS / OpenBao:** **`$0.00` software license**.
* **HCP Vault (Managed):** Dev tier `~$0.03/hr` (`~$22/mo`); Standard/Plus HA production tiers `~$360+/mo`.
