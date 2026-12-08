# Task Q&A Log (`tasks/TASK_LIST.md` — Senior Go `net/http`)

> Short Q&A summaries for questions asked while working manually through [TASK_LIST.md](./TASK_LIST.md).

---

## Task 0.1 — Go Modules (`go mod init`), Latest Version & `pkg.go.dev`

**Q: What is `go mod init github.com/shumon/go-nethttp-senior` if I don't have that GitHub repo? Can I use `practice.com/net-http-go`, `practice/net-http-go`, or `practice`?**
- The module name in `go.mod` is just a **unique import prefix/namespace**—Go does **not** verify or contact GitHub during `go mod init`.
- Locally, all of these work in Go (`go1.27.4`):
  - `go mod init github.com/codewithshumon/go-nethttp-senior` *(best real-world & portfolio habit)*
  - `go mod init practice.com/net-http-go` *(valid domain-style local module)*
  - `go mod init practice/net-http-go` or `go mod init practice` *(valid for local-only apps)*

**Q: What are the main Go module path syntax rules?**
- Allowed characters: lowercase `a-z`, `0-9`, `-`, `_`, `.`, `/`.
- Never include `http://` or `https://`, no double slashes (`//`), no leading `.` segments (`.hidden`, `..`), and no leading `-` in the first segment.
- Do not end with `/v1` or `/v02` (`/v2+` only for major version 2+).
- Avoid single-word stdlib names (`fmt`, `http`, `net`, `os`).

**Q: What is the latest Go version?**
- **`go1.27.4`** (installed locally and set in `go.mod`).

**Q: How do `go get`, `proxy.golang.org`, `pkg.go.dev`, and Go's "dot rule" work?**
- **No central upload registry (unlike PyPI / npm):** You don't upload builds—you push Git code/tags to GitHub, and the **module path itself is the download address**.
- **`proxy.golang.org` & `sum.golang.org`:** When someone runs `go get github.com/codewithshumon/...`, the proxy fetches and caches the Git tag and verifies its checksum. Private company repos use `GOPRIVATE` to bypass the public proxy.
- **`pkg.go.dev`:** Go's public docs site; it automatically generates documentation from public modules fetched via the proxy.
- **Why the dot (`.`) rule exists:**
  - **No dot in first segment** (`fmt`, `net/http`, or local `practice`) = Standard Library or local-only module.
  - **Dot in first segment** (`github.com/...`, `practice.com/...`) = External downloadable module with a domain address.
  - Naming a module `practice` (no dot) works locally on your machine, but remote `go get practice` would be rejected because it has no domain to fetch from.
- **Real-world best practice:** Companies use their real Git path (`github.com/<org>/<service>`); for your own GitHub (`github.com/codewithshumon`), use `github.com/codewithshumon/<repo-name>` (you can update line 1 of `go.mod` anytime before adding internal imports).


---

## Task 0.3 — Docker Compose (`docker-compose.yml`) Common Mistakes

**Q: What needs to be fixed in a PostgreSQL `docker-compose.yml` so `docker compose up -d` and healthchecks work?**
- **Image name:** Must be `postgres:16-alpine` (not `16-alpine service`).
- **Database name consistency:** `POSTGRES_DB` and the healthcheck `pg_isready -U postgres -d go_db` must use the exact same DB name (`go_db`, not `go_bd` in one and `go_db` in the other).
- **Container & volume naming:** Use `container_name: postgres`, mount to `/var/lib/postgresql/data` (single `s`, not `postgressql`), and declare the named volume (`pgdata:`) in the top-level `volumes:` block at the bottom of `docker-compose.yml`.
- **Healthcheck timings:** Adding `interval: 5s`, `timeout: 5s`, and `retries: 5` ensures Compose retries cleanly while Postgres initializes.
