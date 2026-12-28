# Git Release Tags (Annotated Tags, Signed Releases & CI Triggers)

## Short Summary (TL;DR)
* **What it is:** Permanent, human-readable **Git pointers (`v1.5.0`)** marking exact commits shipped to production—commonly used to trigger release pipelines, changelogs, and artifact publishing.
* **How it works:** Always prefer **annotated tags** (`git tag -a v1.5.0 -m "Release 1.5.0"`) over lightweight tags because annotated tags record tagger, date, message, and optional GPG/SSH signature.
* **Real-world production use:** Triggering `on: push: tags: ['v*']` in GitHub Actions to build immutable Docker/binary artifacts, publish GitHub Releases, and update Helm/Terraform module versions.
* **Cost:** **`$0.00` (Free — built into Git)**.

---

## 1. Annotated Tags vs Branches
A **branch** (`main`) moves forward on every commit; a **release tag** (`v1.5.0`) permanently freezes one exact historical release commit for audits, hotfixes, and rollbacks.

---

## 2. How Does It Work?
1. **Create & Push:** `git tag -a v1.5.0 -m "Release v1.5.0" && git push origin v1.5.0` (never move/force-push an already-released tag — cut `v1.5.1` instead!).
2. **Tag Protection Rules:** Configure GitHub/GitLab **tag rulesets** matching `v*` so only release admins/CI bots can create tags and nobody can delete or overwrite historical releases.
3. **Traceability:** Inject tag version into binaries at build time (`-ldflags "-X main.version=$TAG"`) and expose `/version` or metric labels in production.

---

## 3. How It Is Used in Real-World Production Apps
* **Module Consumption:** Consumers pin exact releases like `git::https://.../tf-vpc.git?ref=v2.3.0` instead of floating `@main`.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
