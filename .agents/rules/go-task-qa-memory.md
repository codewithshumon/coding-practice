---
trigger: always_on
description: Agent memory and mandatory Q&A logging rules for the Senior Go net/http learning tasks in tasks/TASK_LIST.md.
---

# Go `net/http` Task Learning — Agent Memory & Rules

## 1. Project Memory
- **Workspace:** `/home/shumon/Documents/coding-practice` (`net-http-go` branch).
- **Task Checklist:** `/home/shumon/Documents/coding-practice/tasks/TASK_LIST.md`.
- **Q&A Log File:** `/home/shumon/Documents/coding-practice/tasks/task-question-answer.md`.
- **User Context:**
  - Already knows Echo; learning pure `net/http` (Go `1.27.4`), PostgreSQL (`pgx/v5`), concurrency, `-race` testing, and production patterns for a **Senior Go Developer** role.
  - GitHub username: `github.com/codewithshumon`.
  - **Manual-build rule:** The user writes the application code manually step by step from `tasks/TASK_LIST.md`. Do **not** generate or write the Go app source files for them unless explicitly requested.

## 2. Automatic Q&A Update Rule (Always Active)
Whenever the user asks **any question** related to a task, command, Go concept, error, library, or step from `/home/shumon/Documents/coding-practice/tasks/TASK_LIST.md`:

1. **Answer clearly in chat** (concise, accurate, easy to understand).
2. **Always update `/home/shumon/Documents/coding-practice/tasks/task-question-answer.md`:**
   - **Never include task numbers** in headings (it is a Q&A log, not a task list).
   - Use **clean sequential serial numbers** for headings (`## 1. <Topic>`, `## 2. <Topic>`, `## 3. <Topic>`, ...).
   - Include each main point of the question and its answer concisely.
   - If the user asks follow-up questions on an existing topic, **update that existing section** instead of creating duplicate sections.
   - Keep entries short, accurate, and easy to review later.
