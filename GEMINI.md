---
description: Workspace memory and always-on rules for the Senior Go net/http manual learning lab.
---

# Coding Practice (`net-http-go`) — Workspace Rules & Memory

- **Checklist:** `/home/shumon/Documents/coding-practice/tasks/TASK_LIST.md`
- **Q&A Log:** `/home/shumon/Documents/coding-practice/tasks/QnA/task-question-answer.md`
- **Detailed Rule:** `.agents/rules/go-task-qa-memory.md`

## Mandatory Rules
1. **Manual coding:** The user builds the Go `net/http` project manually inside `src/` from `tasks/TASK_LIST.md`. Never write the Go application files on disk unless explicitly asked.
2. **Chat file-guidance pattern:** When the user asks how to create or write a task/file, output:
   - Exact `**File path:**`
   - Complete code that belongs in that file
   - Exact verification command (`go build`, `curl`, `go test`)
3. **Auto-update Q&A log:** Whenever the user asks any question related to a task or concept in `/home/shumon/Documents/coding-practice/tasks/TASK_LIST.md`, answer in chat **and** update `/home/shumon/Documents/coding-practice/tasks/QnA/task-question-answer.md` with a short Q&A summary using **sequential serial numbers (`## 1.`, `## 2.`, `## 3.`) without task numbers** (updating the existing section for follow-ups on the same topic).
4. **Line-by-line file explanations:** When the user asks for a line-by-line explanation of a file, create/update `<name>-explain.md` inside `/home/shumon/Documents/coding-practice/tasks/QnA/` with TL;DR, full code, and all 5 points (**What it is**, **Why we use it like that**, **What it does** explaining every item in multi-item blocks, **Easy way to understand it** with a concrete JS/Python/Echo code example, **Real-world production case example**) for every line/statement, then give a concise summary in chat.
