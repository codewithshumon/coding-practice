# Line-by-Line Explanation: `src/internal/config/config.go`

> **Source file:** `src/internal/config/config.go`

## Short Summary (TL;DR)
- **What it does:** Loads environment variables (from `.env` locally or OS env vars in production) into a strongly typed `Config` struct, applies safe defaults, and refuses to start if required secrets/URLs (`DATABASE_URL`, `API_KEY`) are missing.
- **Why it is needed:** Scattering `os.Getenv(...)` across handlers makes code fragile, untestable, and prone to silent bugs when an env var is missing or misspelled.
- **Real-world production rule:** Twelve-Factor App pattern — configuration comes from the environment, is validated once at startup (**fail fast**), and is passed explicitly as a struct (`*Config`) to services.

---

## Complete Source Code

```go
package config

import (
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

type Config struct {
	Host         string
	Port         string
	Env          string
	LogLevel     string
	DatabaseURL  string
	APIKey       string
	ReadTimeout  time.Duration
	WriteTimeout time.Duration
	IdleTimeout  time.Duration
}

func Load() (*Config, error) {
	// Load ../.env when running from src/, or .env if running from root.
	_ = godotenv.Load("../.env", ".env")

	cfg := &Config{
		Host:         getEnv("HOST", "127.0.0.1"),
		Port:         getEnv("PORT", "5000"),
		Env:          getEnv("ENV", "development"),
		LogLevel:     getEnv("LOG_LEVEL", "info"),
		DatabaseURL:  getEnv("DATABASE_URL", ""),
		APIKey:       getEnv("API_KEY", ""),
		ReadTimeout:  10 * time.Second,
		WriteTimeout: 10 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	var missing []string
	if cfg.DatabaseURL == "" {
		missing = append(missing, "DATABASE_URL")
	}
	if cfg.APIKey == "" {
		missing = append(missing, "API_KEY")
	}
	if len(missing) > 0 {
		return nil, fmt.Errorf("missing required environment variables: %s", strings.Join(missing, ", "))
	}

	return cfg, nil
}

func getEnv(key, fallback string) string {
	if val := strings.TrimSpace(os.Getenv(key)); val != "" {
		return val
	}
	return fallback
}
```

---

## Line-by-Line Breakdown

### Line 1: `package config`
- **What it is:** The Go package declaration for this file.
- **Why we use it like that:** Every `.go` file must declare its package on line 1, and matching the folder name (`internal/config` → `package config`) is standard Go convention. Putting it under `internal/` tells the Go compiler to block external repositories from importing it.
- **What it does:** Groups this file (and any other files in `src/internal/config/`) into the `config` namespace so `main.go` can import `"github.com/shumon/go-nethttp/internal/config"` and call `config.Load()`.
- **Easy way to understand it:** Like exporting a module folder in JS (`import * as config from './internal/config'`) or Python (`from internal import config`), except `internal/` is enforced by the Go compiler as private to your project.
- **Real-world production case example:** In a payments microservice, `internal/config` holds database, Stripe key, and Kafka broker settings privately so outside repos cannot depend on your internal config layout.

---

### Lines 3–10: `import ( ... )`
- **What it is:** The grouped import block listing Go standard library packages first, then a blank line, then third-party packages from `go.mod`.
- **Why we use it like that:** `gofmt` / `goimports` separates built-in Go packages from external dependencies so any reviewer immediately sees what comes from Go itself vs. external libraries.
- **What it does:** Loads 5 packages into this file:
  - `fmt` — formatting strings and creating formatted `error` messages (`fmt.Errorf`).
  - `os` — reading operating system environment variables (`os.Getenv`).
  - `strings` — cleaning whitespace (`strings.TrimSpace`) and joining lists (`strings.Join`).
  - `time` — typed time durations (`time.Duration`, `time.Second`) for HTTP server timeouts.
  - `github.com/joho/godotenv` — third-party library that reads `.env` files into OS env vars.
- **Easy way to understand it:** Just like the top of a Node.js file where built-in modules come before npm packages:
  ```js
  import fs from 'node:fs';       // built-in (like fmt, os, strings, time)
  import dotenv from 'dotenv';    // npm package (like github.com/joho/godotenv)
  ```
- **Real-world production case example:** Enforced in CI pipelines via `gofmt` / `golangci-lint` across team PRs so import ordering never creates noisy diffs.

#### Line 4: `"fmt"`
- **What it is:** Standard library formatting package.
- **Why we use it like that:** Provides `fmt.Errorf` to build descriptive error values when configuration fails validation.
- **What it does:** Formats text and creates structured `error` values with placeholders like `%s`.
- **Easy way to understand it:** Like JavaScript template literals inside an error: ``new Error(`missing: ${list}`)`` or Python f-strings `ValueError(f"missing: {list}")`.
- **Real-world production case example:** Formatting startup errors like `fmt.Errorf("invalid PORT %q: %w", raw, err)` so Kubernetes crash logs show the exact broken variable.

#### Line 5: `"os"`
- **What it is:** Standard library operating system package.
- **Why we use it like that:** Gives direct access to process environment variables via `os.Getenv`.
- **What it does:** Reads environment variables injected by your shell, `.env`, or Docker/Kubernetes.
- **Easy way to understand it:** Exact equivalent of `process.env.KEY` in Node.js or `os.getenv("KEY")` in Python.
- **Real-world production case example:** Reading `DATABASE_URL` injected into a container by AWS ECS Secrets Manager or Kubernetes Secrets.

#### Line 6: `"strings"`
- **What it is:** Standard library string utility package.
- **Why we use it like that:** Provides `strings.TrimSpace` (stripping accidental spaces in `.env`) and `strings.Join` (turning `[]string{"A", "B"}` into `"A, B"`).
- **What it does:** Trims whitespace and joins string slices cleanly.
- **Easy way to understand it:** Equivalent to JS `str.trim()` and `arr.join(", ")`, or Python `s.strip()` and `", ".join(arr)`.
- **Real-world production case example:** Trimming accidental spaces or `\r\n` copied into a CI secret so API keys don't silently fail authentication.

#### Line 7: `"time"`
- **What it is:** Standard library time and duration package.
- **Why we use it like that:** Go represents durations with a strict type (`time.Duration`) instead of raw integers, preventing bugs where one engineer passes seconds and another assumes milliseconds.
- **What it does:** Provides `time.Duration` and unit constants like `time.Second`.
- **Easy way to understand it:** In JS `setTimeout(fn, 5000)` you have to guess if `5000` is ms or seconds; in Go `5 * time.Second` makes the unit explicit and type-checked (similar to Python `timedelta(seconds=5)`).
- **Real-world production case example:** Passing `cfg.ReadTimeout` directly into `http.Server{ReadTimeout: cfg.ReadTimeout}` without manual millisecond conversion.

#### Line 9: `"github.com/joho/godotenv"`
- **What it is:** Third-party Go module (installed in `src/go.mod`) for loading `.env` files.
- **Why we use it like that:** Go does not auto-read `.env` files. `godotenv` loads `.env` into OS env vars in local dev so `os.Getenv` works identically in both local and production.
- **What it does:** Parses `.env` key-value pairs and puts them into the process environment.
- **Easy way to understand it:** Identical to `dotenv.config()` in Node.js/Express or `python-dotenv` (`load_dotenv()`) in Python/FastAPI.
- **Real-world production case example:** Local developers run `go run ./cmd/api` with `.env`, while production Kubernetes skips `.env` and injects real secrets into `os.Getenv` using the exact same `config.Load()` code.

---

### Lines 12–22: `type Config struct { ... }`
- **What it is:** An exported struct defining the full configuration schema for the application.
- **Why we use it like that:** Grouping settings into one typed struct gives compile-time checks, IDE autocomplete, and easy unit testing (you can pass `&Config{...}` in tests without mutating global env vars).
- **What it does:** Defines a structured blueprint holding 9 settings:
  - `Host`, `Port` — network address & TCP port for the HTTP server.
  - `Env`, `LogLevel` — runtime mode (`development`/`production`) and logger verbosity.
  - `DatabaseURL`, `APIKey` — required database DSN and auth secret.
  - `ReadTimeout`, `WriteTimeout`, `IdleTimeout` — HTTP server network timeout durations.
- **Easy way to understand it:** Just like a FastAPI `class Settings(BaseSettings):` in Pydantic, or a TypeScript `interface Config { host: string; port: string; ... }` validated once at startup.
- **Real-world production case example:** Passed into `app.NewServer(cfg, dbPool, logger)` at boot so every layer reads from one consistent configuration object.

#### Line 13: `Host string`
- **What it is:** Struct field storing the IP/hostname to bind the HTTP server to.
- **Why we use it like that:** Local dev uses `127.0.0.1` (localhost only), while Docker/containers use `0.0.0.0` (reachable from outside the container).
- **What it does:** Stores the host string (`"127.0.0.1"` by default).
- **Easy way to understand it:** Same as `host` in `app.listen(port, host)` in Express.js or `uvicorn --host 127.0.0.1` in FastAPI.
- **Real-world production case example:** Set `HOST=0.0.0.0` in Docker/ECS so the load balancer can forward health checks and traffic into the container.

#### Line 14: `Port string`
- **What it is:** Struct field storing the TCP port as a string.
- **Why we use it like that:** Go's `http.Server.Addr` expects `"host:port"` as a string (e.g., `"127.0.0.1:5000"`), and cloud hosts always pass `PORT` as an env var.
- **What it does:** Holds the port number (`"5000"` by default).
- **Easy way to understand it:** Same as `const port = process.env.PORT || "5000"` in Node.js/Express.
- **Real-world production case example:** Cloud Run or Railway injects `PORT=8080`; your Go app binds dynamically without rebuilding.

#### Line 15: `Env string`
- **What it is:** Struct field storing the runtime environment name (`development`, `staging`, `production`).
- **Why we use it like that:** Lets your app adjust behavior per environment (e.g., human-readable logs in dev vs. JSON logs in prod, disabling debug endpoints in prod).
- **What it does:** Holds the current environment name.
- **Easy way to understand it:** Same as `process.env.NODE_ENV` (`"development"` / `"production"`) in Node.js.
- **Real-world production case example:** If `cfg.Env == "production"`, enforce `Secure: true` cookies and structured JSON `slog` output.

#### Line 16: `LogLevel string`
- **What it is:** Struct field controlling logging verbosity (`debug`, `info`, `warn`, `error`).
- **Why we use it like that:** Changing log volume via env var avoids redeploying code when debugging an incident or cutting log storage costs.
- **What it does:** Holds the configured log level string.
- **Easy way to understand it:** Same as `LOG_LEVEL=debug` in Pino/Winston (JS) or Python `logging` (`INFO` vs `DEBUG`).
- **Real-world production case example:** Run `LOG_LEVEL=info` in production to keep Datadog/CloudWatch bills low, and set `LOG_LEVEL=debug` on one canary pod during an outage.

#### Line 17: `DatabaseURL string`
- **What it is:** Struct field holding the full PostgreSQL connection string (DSN).
- **Why we use it like that:** Keeps DB host, user, password, and DB name out of Go code so local Docker Postgres and production RDS use the exact same binary.
- **What it does:** Stores the connection URL passed into `pgxpool.ParseConfig(cfg.DatabaseURL)`.
- **Easy way to understand it:** Exact same `DATABASE_URL` string you pass to Prisma/Sequelize in JS or SQLAlchemy (`create_engine(DATABASE_URL)`) in FastAPI.
- **Real-world production case example:** `postgres://app_user:secret@prod-rds.internal:5432/orders?sslmode=require` injected via AWS Secrets Manager.

#### Line 18: `APIKey string`
- **What it is:** Struct field holding the expected secret API key for protected endpoints.
- **Why we use it like that:** Hardcoding secrets in source code leaks them in Git history; env injection allows key rotation without code changes.
- **What it does:** Stores the secret key compared by auth middleware.
- **Easy way to understand it:** Same as `process.env.API_KEY` checked in an Express/Echo auth middleware (`req.headers['x-api-key'] === config.apiKey`).
- **Real-world production case example:** Internal admin/webhook routes validate incoming `X-API-Key` against `cfg.APIKey` using `subtle.ConstantTimeCompare`.

#### Lines 19–21: `ReadTimeout time.Duration`, `WriteTimeout time.Duration`, `IdleTimeout time.Duration`
- **What it is:** Typed duration fields for Go's `http.Server` network timeouts.
- **Why we use it like that:** By default, Go's `http.Server` has `0` (no timeout), which leaves sockets open forever against slow/broken clients (Slowloris DoS).
- **What it does:** Stores max wait to read a request (`ReadTimeout`), max time to write a response (`WriteTimeout`), and max keep-alive idle time (`IdleTimeout`).
- **Easy way to understand it:** Like setting `server.requestTimeout`, `server.headersTimeout`, and `server.keepAliveTimeout` on Node's `http.Server`, or `timeout-keep-alive` in Uvicorn/FastAPI.
- **Real-world production case example:** Behind Nginx or AWS ALB, `IdleTimeout: 60s` and `ReadTimeout: 10s` stop dead client sockets from exhausting container file descriptors.

---

### Line 24: `func Load() (*Config, error) {`
- **What it is:** Exported (capital `L`) constructor function returning a `*Config` pointer and an `error`.
- **Why we use it like that:** Returning `(*Config, error)` instead of calling `os.Exit(1)` directly lets `main.go` handle startup failure cleanly and makes `Load()` unit-testable.
- **What it does:** Loads `.env`, builds `Config`, validates required variables, and returns either `(&Config{...}, nil)` or `(nil, err)`.
- **Easy way to understand it:** Like a JS `function loadConfig(): Config` that `throw`s on missing env vars—except Go returns `(cfg, err)` as explicit values instead of throwing exceptions:
  ```js
  // JS:   const cfg = loadConfig(); // throws on error
  // Go:   cfg, err := config.Load() // returns (value, error)
  ```
- **Real-world production case example:** `cfg, err := config.Load()` is called at the top of `cmd/api/main.go`; on error, `main` logs JSON and exits with code `1`.

---

### Lines 25–26: `_ = godotenv.Load("../.env", ".env")`
- **What it is:** Comment plus a call to `godotenv.Load(...)` whose returned `error` is intentionally ignored via `_ =`.
- **Why we use it like that:** Passing `"../.env", ".env"` finds root `.env` when running inside `src/` AND `.env` when running from root. Ignoring the error ensures production containers (which have no `.env` file) don't crash.
- **What it does:** Loads `.env` variables if a `.env` file exists; does nothing if no `.env` file is present.
- **Easy way to understand it:** Like in Node.js writing `try { dotenv.config({ path: ['../.env', '.env'] }); } catch {}` so local `.env` works and prod without `.env` doesn't fail.
- **Real-world production case example:** A Docker `distroless` production container has no `.env` file baked in—Kubernetes injects env vars directly, and `_ = godotenv.Load(...)` silently continues.

---

### Lines 28–38: `cfg := &Config{ ... }`
- **What it is:** Short variable declaration (`:=`) creating a new `Config` struct on the heap and storing its memory address (`&Config{...}`) in `cfg`.
- **Why we use it like that:** Assigning every field in one struct literal is clean and readable, and using a pointer (`*Config`) avoids copying the struct when passing it around.
- **What it does:** Builds and populates `cfg` with values from env vars or safe defaults.
- **Easy way to understand it:** Like creating a config object in JS:
  ```js
  const cfg = {
    host: getEnv("HOST", "127.0.0.1"),
    port: getEnv("PORT", "5000"),
    ...
  };
  ```
- **Real-world production case example:** Standard 12-factor config object passed to DB pool, router, and HTTP server initialization.

#### Lines 29–34: `Host`, `Port`, `Env`, `LogLevel`, `DatabaseURL`, `APIKey` via `getEnv(...)`
- **What it is:** Field assignments calling `getEnv(envKey, fallback)` for each string field.
- **Why we use it like that:** Safe, non-secret settings (`HOST`, `PORT`, `ENV`, `LOG_LEVEL`) get convenient defaults, while secrets (`DATABASE_URL`, `API_KEY`) get `""` so they **must** be supplied explicitly—never hardcode real secrets as defaults!
- **What it does:** Sets each field to the trimmed env value or its fallback string.
- **Easy way to understand it:** Like `host: process.env.HOST || "127.0.0.1"` for safe options vs. `apiKey: process.env.API_KEY || ""` (empty so validation catches it if missing).
- **Real-world production case example:** Prevents a dangerous bug where a default `"dev-password"` accidentally runs in staging or production.

#### Lines 35–37: `ReadTimeout: 10 * time.Second`, `WriteTimeout: 10 * time.Second`, `IdleTimeout: 60 * time.Second`
- **What it is:** Duration literals assigning `10s`, `10s`, and `60s` to the three timeout fields.
- **Why we use it like that:** `time.Duration` counts nanoseconds under the hood, so multiplying by `time.Second` makes durations human-readable (`10 * time.Second` instead of `10000000000`).
- **What it does:** Configures safe default HTTP server timeouts.
- **Easy way to understand it:** Just like writing `10 * 1000` in JS (`10s` in ms) so nobody misreads `10000`, except Go builds the unit right into `time.Second`.
- **Real-world production case example:** Production REST APIs typically enforce `10s` read/write timeouts and `60s` keep-alive idle timeouts (raising `WriteTimeout` only for streaming/upload servers).

---

### Line 40: `var missing []string`
- **What it is:** Declares a `nil` slice of strings named `missing`.
- **Why we use it like that:** In Go, a `nil` slice works with `append(...)` and `len(...)` immediately—no `make([]string, 0)` needed.
- **What it does:** Creates an empty list to collect the names of any missing required env vars.
- **Easy way to understand it:** Equivalent to `const missing = [];` in JavaScript or `missing = []` in Python.
- **Real-world production case example:** Collecting all missing config keys in one pass so DevOps fixes every missing variable in one deploy instead of restarting 5 times.

---

### Lines 41–46: `if cfg.DatabaseURL == ""` and `if cfg.APIKey == ""`
- **What it is:** Guard checks appending `"DATABASE_URL"` and `"API_KEY"` to `missing` if empty.
- **Why we use it like that:** Checking both independently gives one complete error listing *all* missing required vars instead of stopping at the first missing one.
- **What it does:** Records which required env vars were not provided.
- **Easy way to understand it:** Same as in JS:
  ```js
  if (!cfg.databaseURL) missing.push("DATABASE_URL");
  if (!cfg.apiKey) missing.push("API_KEY");
  ```
- **Real-world production case example:** In Kubernetes rollouts, a broken Helm chart fails in `<10ms` at boot with every missing secret clearly listed in pod logs.

---

### Lines 47–49: `if len(missing) > 0 { return nil, fmt.Errorf("missing required environment variables: %s", strings.Join(missing, ", ")) }`
- **What it is:** Fail-fast error return triggered when `missing` is non-empty.
- **Why we use it like that:** `len(missing) > 0` safely handles both `nil` and empty slices, and `strings.Join` formats a clean message listing the exact missing keys without exposing any secret values.
- **What it does:** Stops `Load()` immediately and returns `(nil, error)`.
- **Easy way to understand it:** Exact equivalent of JS:
  ```js
  if (missing.length > 0) {
    throw new Error(`missing required environment variables: ${missing.join(", ")}`);
  }
  ```
- **Real-world production case example:** Surfaces clear startup failures in Sentry/PagerDuty/CloudWatch logs during bad deployments.

---

### Line 51: `return cfg, nil`
- **What it is:** Happy-path return at the end of `Load()`.
- **Why we use it like that:** Idiomatic Go checks/returns errors early above so the success path stays flat and unindented at the bottom.
- **What it does:** Returns the valid `*Config` pointer and `nil` (meaning no error).
- **Easy way to understand it:** Like returning `[cfg, null]` in JS or `(cfg, None)` in Python after all validation passes.
- **Real-world production case example:** Standard shallow control flow expected in Go PR reviews.

---

### Lines 54–59: `func getEnv(key, fallback string) string { ... }`
- **What it is:** Unexported (lowercase `g`) helper function visible only inside `package config`.
- **Why we use it like that:** Avoids repeating `os.Getenv` + `TrimSpace` + empty checks 6 times in `Load()`, while keeping the helper private to this package.
- **What it does:** Reads env var `key`, trims spaces, and returns it if non-empty; otherwise returns `fallback`.
- **Easy way to understand it:** Equivalent to a private JS helper:
  ```js
  function getEnv(key, fallback) {
    const val = (process.env[key] || "").trim();
    return val !== "" ? val : fallback;
  }
  ```
- **Real-world production case example:** Every Go service keeps small helpers like `getEnv`, `getEnvInt`, and `getEnvDuration` in `internal/config` to keep `Load()` concise.

#### Line 55: `if val := strings.TrimSpace(os.Getenv(key)); val != "" {`
- **What it is:** Go's `if` with a short initialization statement (`val := ...`) followed by a condition (`; val != ""`).
- **Why we use it like that:** Limits `val` to live *only* inside the `if` block (cleaner scope), and `TrimSpace` treats whitespace-only strings (`"   "`) as empty.
- **What it does:** Fetches the env var, trims spaces, stores it in `val`, and enters the `if` block only if `val` is non-empty.
- **Easy way to understand it:** Like Python's walrus operator `if (val := os.getenv(key, "").strip()) != "":` or JS `const val = ...; if (val !== "") { ... }` scoped tightly to the `if`.
- **Real-world production case example:** Protects against copy-pasted `.env` or CI secrets that have trailing spaces or accidental blank lines (`PORT=   `).

#### Lines 56–58: `return val` / `return fallback`
- **What it is:** Early return of `val` inside the `if`, followed by `return fallback` outside.
- **Why we use it like that:** In Go, you omit `else` whenever the `if` branch already ends with `return` (cleaner, flatter code).
- **What it does:** Returns the cleaned env var value when present, or the fallback default when missing/blank.
- **Easy way to understand it:** Same as JS:
  ```js
  if (val !== "") return val;
  return fallback;
  ```
- **Real-world production case example:** Enforced by Go linters (`revive` / `golangci-lint`'s `if-return` / `else` rules) in production codebases.
