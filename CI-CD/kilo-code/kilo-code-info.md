# Kilo Code (AI Coding Assistant)

## Short Summary (TL;DR)
* **What it is:** An open-source **VS Code / JetBrains AI coding agent extension** (combining features from Roo Code & Cline) with specialized modes (`Architect`, `Code`, `Debug`, `Ask`) for multi-file editing and terminal execution.
* **How it works:** Runs inside your IDE and lets you **Bring Your Own Key (BYOK)** or connect to OpenRouter, Anthropic, OpenAI, Google Gemini, AWS Bedrock, or local Ollama models—giving full control over model choice and cost.
* **Real-world production use:** Rapidly scaffolding microservices, Dockerfiles, Helm/Kubernetes manifests, and debugging failing tests right inside VS Code with diff previews before applying.
* **Cost:** **Extension itself is `$0.00` (Open Source)**; you pay only your chosen LLM provider's token usage (or `$0` using free-tier/local Ollama models).

---

## 1. What Is Kilo Code?
**Kilo Code** is an IDE-native AI coding agent that separates planning (`Architect` mode), implementation (`Code` mode), and troubleshooting (`Debug` mode).

---

## 2. How Does It Work?
1. **Mode Switching:** Plan architecture first $\rightarrow$ switch to `Code` to edit files and run tests $\rightarrow$ approve/reject every file diff and terminal command.
2. **Model Flexibility:** Switch between heavy reasoning models for architecture and fast/cheap models for boilerplate edits.

---

## 3. How It Is Used in Real-World Production Apps
* **IDE-Driven Development & Refactors:** Generating typed NestJS/Go/Python endpoints, Dockerfiles, and unit tests while keeping credentials out of prompts.

---

## 4. What Is the Cost?
* **Extension:** **`$0.00` (Free & Open Source)**.
* **Model Tokens:** Pay-as-you-go via API provider (or `$0` with local Ollama).
