# Environment Files (`.env`, `12-Factor`, Precedence & Security)

## Short Summary (TL;DR)
* **What it is:** Plaintext `KEY=VALUE` files (`.env`, `.env.local`, `.env.example`) used to store runtime configuration locally and load it into Docker Compose, systemd, or dev apps.
* **How it works:** Tools parse lines into process environment variables—often with layered precedence (OS env > `.env.local` > `.env`). **Never commit real `.env` files with secrets to Git!**
* **Real-world production use:** Committing `.env.example` (documented template with dummy values), ignoring `.env*` in `.gitignore`, and replacing local `.env` files in prod with Secrets Manager / Vault / K8s Secrets.
* **Cost:** **`$0.00` (Free)**.

---

## 1. What Are Environment Files?
`.env` files make local development effortless so every engineer configures ports, URLs, and flags consistently without editing source code.

---

## 2. How Does It Work?
1. **Repo Hygiene:** Commit `.env.example`, add `.env` and `.env.*` to `.gitignore`, and run **`gitleaks`/`trufflehog`** in CI/pre-commit hooks to block accidental commits.
2. **Safe Loading in Bash:** Use `set -a; source .env; set +a` *only* on trusted files (sourcing executes arbitrary shell code!).
3. **Docker Compose & Systemd:** `env_file: .env` (Compose) and `EnvironmentFile=/run/app.env` (`chmod 600` in systemd).
4. **Encrypted Alternative:** If you *must* store config in Git, encrypt with **SOPS + age/KMS**.

---

## 3. How It Is Used in Real-World Production Apps
* **Prod Separation:** Generate ephemeral tmpfs env files at boot from AWS Secrets Manager/SSM (or inject via ESO/Vault)—zero static `.env` files sitting on disk.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
