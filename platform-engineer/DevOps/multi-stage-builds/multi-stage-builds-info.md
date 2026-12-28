# Docker Multi-Stage Builds (Builder vs Minimal Runtime)

## Short Summary (TL;DR)
* **What it is:** Using multiple `FROM` stages inside one `Dockerfile` so heavy build tools/SDKs/compilers stay in the `builder` stage while only the tiny compiled artifact enters the final runtime image.
* **How it works:** Compile in `FROM golang:1.23 AS builder` (or Node/Python wheel builder), then `COPY --from=builder /out/app /app` into `distroless`, `scratch`, or `alpine`.
* **Real-world production use:** Shrinking Go images from ~800 MB to ~15 MB, Node images by 60–80%, slashing registry storage/pull times, and removing compilers/shells that attackers could abuse.
* **Cost:** **`$0.00` (Free — built into Docker/BuildKit)**.

---

## 1. What Are Multi-Stage Builds?
Production containers only need the runtime artifact—never `gcc`, `git`, `devDependencies`, unit tests, or SSH clients.

---

## 2. How Does It Work?
1. **Pattern:**
   ```dockerfile
   FROM node:22-slim AS builder
   WORKDIR /app
   COPY package*.json ./
   RUN npm ci
   COPY . .
   RUN npm run build && npm prune --omit=dev

   FROM gcr.io/distroless/nodejs22-debian12:nonroot
   WORKDIR /app
   COPY --from=builder /app/dist ./dist
   COPY --from=builder /app/node_modules ./node_modules
   CMD ["dist/server.js"]
   ```
2. **Build Targets:** Build a specific stage locally with `docker build --target test .` for CI test runs inside the same Dockerfile.

---

## 3. How It Is Used in Real-World Production Apps
* **Speed + Security:** Smaller images pull faster during autoscaling cold starts (EKS/ECS) and show far fewer Trivy CVEs.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
