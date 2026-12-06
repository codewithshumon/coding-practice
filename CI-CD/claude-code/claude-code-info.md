# Claude Code (AI Coding CLI Agent)

## Short Summary (TL;DR)
* **What it is:** Anthropic's **agentic terminal/IDE coding CLI** (`claude`) that reads your codebase, edits files, runs shell/git/kubectl/terraform commands, and debugs CI/CD or infrastructure issues directly in your workspace.
* **How it works:** Connects to Claude models (Sonnet/Opus) with tool-use capabilities (file read/write, bash execution, MCP servers, `CLAUDE.md` project memory/rules) to execute multi-step engineering tasks with user permission prompts.
* **Real-world production use:** Accelerates writing Terraform modules, Helm charts, GitHub Actions/Jenkinsfiles, debugging Kubernetes `CrashLoopBackOff`/`CreateContainerConfigError`, generating unit tests, and reviewing PRs.
* **Cost:** Included with **Claude Pro (`$20/mo`)** or **Claude Max (`$100–$200/mo`)**, or pay-as-you-go via **Anthropic API / AWS Bedrock / Google Vertex AI** token pricing.

---

## 1. What Is Claude Code?
**Claude Code** is a command-line AI engineering agent that operates inside your local repo rather than copy-pasting snippets from a browser chat.

---

## 2. How Does It Work?
1. **`CLAUDE.md` & Custom Commands:** Reads project conventions, stack rules, and slash commands directly from the repo.
2. **MCP (Model Context Protocol):** Connects to GitHub, Kubernetes, Sentry, or Postgres tools safely.

---

## 3. How It Is Used in Real-World Production Apps
* **DevOps & Platform Productivity:** Scaffolding boilerplate Terraform/Helm files, diagnosing failed CI logs, writing migration scripts, and enforcing repo standards in PR reviews.
* **Safety Rule:** Always review `git diff` and `terraform plan` before applying AI-generated infra changes to production.

---

## 4. What Is the Cost?
* **Claude Pro:** `$20/month` (moderate usage); **Claude Max:** `$100` or `$200/month` (heavy usage).
* **API / Bedrock / Vertex AI:** Pay-per-million input/output tokens.
