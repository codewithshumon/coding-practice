# Amazon EKS Backend `/health`, ALB & Target Group Verification Q&A

**Services:** Amazon EKS (`v1.37`), Application Load Balancer (`ELBv2`), Target Groups (`target-type: ip`), AWS CLI (`v2` + JMESPath), `kubectl exec`  
**Topic:** Part-by-Part Breakdown of Checking `/health` Inside a Running Pod, Verifying ALB `active` State & DNS via `aws elbv2 describe-load-balancers`, and Inspecting Target Group Health Across Pods via `describe-target-health`

---

## Q1: What does `kubectl exec -n voiceseek-prod deploy/backend -- wget -qO- http://localhost:4000/health; echo` do?

### Short Summary

It executes **`wget`** *inside* the running `backend` container to hit `http://localhost:4000/health` directly — bypassing the ALB, DNS, and Ingress. This isolates **application + downstream connectivity** (`RDS PostgreSQL`, `Valkey Redis`, `Go dialer`) from **networking / Load Balancer** issues.

---

### Detailed Explanation

#### 1. Part-by-Part Command Breakdown

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`kubectl exec`** | Runs a one-off shell command *inside* an already-running container via the Kubernetes API server. | Lets you test internal-only services (`ClusterIP` / `localhost`) with **zero SSH** and **no public exposure**! |
| **`-n voiceseek-prod`** | Target namespace containing VoiceSeek workloads. | Keeps the lookup scoped to the production namespace. |
| **`deploy/backend`** | Targets a healthy Pod owned by the `backend` Deployment automatically. | You don't have to copy/paste a random Pod hash like `backend-8695468c74-264sw`! |
| **`--`** | Separator telling `kubectl` *"everything after this goes to the container, not to `kubectl`."* | Prevents `kubectl` from misinterpreting flags like `-qO-` as `kubectl` flags. |
| **`wget -qO-`** | **`-q`** = quiet (no progress bar), **`-O-`** = write response body straight to stdout (`-`). | Works on minimal Alpine images where **`curl` is often NOT installed** (Alpine ships BusyBox `wget` by default). |
| **`http://localhost:4000/health`** | Hits the NestJS health endpoint on container port `4000` (excluded from `/api/v1` global prefix). | Returns JSON showing `{ status, db, redis, dialer }` so you verify all 3 backend dependencies in one shot! |
| **`; echo`** | Prints a trailing newline after the JSON output. | Keeps your terminal prompt cleanly on the next line if the API omits a final newline. |

### Common Gotchas & Interview Takeaways

* **`curl: command not found` on Alpine images:** Most production Node.js/Go Alpine containers omit `curl` to shrink image size and attack surface — `wget -qO-` works out of the box on BusyBox Alpine (and if even `wget` is absent in a distroless image, use `kubectl port-forward deploy/backend 4000:4000` and curl from your laptop!).
* **Always debug inside-out:** If `localhost:4000/health` works inside the Pod but `https://voiceseek.shumon.site/health` fails, the app is **healthy** — the bug is in the **Service, Ingress, Target Group, Security Group, or DNS**.

---

## Q2: What does `aws elbv2 describe-load-balancers ... --query ... --output table` check?

### Short Summary

It asks AWS's ELBv2 API for the shared ALB created by the **AWS Load Balancer Controller**, filters for names containing **`voiceseek`**, and prints a clean table with **Name**, **State (`provisioning` vs `active`)**, and the public **DNSName** needed for your Namecheap `CNAME` record.

---

### Detailed Explanation

#### Part-by-Part Breakdown

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`aws elbv2 describe-load-balancers`** | Lists Application & Network Load Balancers (v2 API; classic ELB uses `elb`). | Confirms the Kubernetes `Ingress` (`02-ingress.yaml`) actually triggered AWS to create a real ALB! |
| **`--region us-east-2`** | Scopes the query to Ohio (`us-east-2`). | ALBs are **regional** — omitting the region may return empty if your CLI default differs. |
| **`--query "LoadBalancers[?contains(LoadBalancerName,'voiceseek')]"`** | Client-side **JMESPath filter** returning only ALBs whose name includes `voiceseek`. | Ignores unrelated ALBs in the same AWS account. |
| **`.[LoadBalancerName,State.Code,DNSName]`** | Selects only 3 columns instead of hundreds of lines of JSON. | `State.Code` must be **`active`** (takes ~2–4 min after `provisioning`); `DNSName` is the exact target for your DNS `CNAME` (`voiceseek.shumon.site`). |
| **`--output table`** | Formats the selected columns as a readable ASCII table. | Instant human scan during troubleshooting or live demos. |

### Common Gotchas & Interview Takeaways

* **Why Kubernetes creates `k8s-voiceseekshared-...` names:** AWS Load Balancer Controller derives the ALB name from `alb.ingress.kubernetes.io/group.name: voiceseek-shared` (removing hyphens) plus a short hash so multiple `Ingress` objects in the same group safely share **1 ALB**.
* **Never hardcode an ALB IP address:** ALB IPs rotate automatically during AWS scaling/maintenance — always point DNS (`CNAME` / Route 53 `Alias`) at **`DNSName`**.

---

## Q3: What does the `for TG in ...; do aws elbv2 describe-target-health ...; done` loop do?

### Short Summary

It finds every Target Group created for your cluster/app, loops through their ARNs, and prints the **exact Pod IP**, **container port**, **health status** (`initial`, `healthy`, `unhealthy`, `draining`), and **failure reason** (e.g., `Target.ResponseCodeMismatch`, `Target.Timeout`) for every registered target.

---

### Detailed Explanation

#### 1. Part-by-Part Breakdown

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`for TG in $(...); do ... done`** | Bash loop iterating over each Target Group ARN printed by the inner command. | One ALB typically has **multiple Target Groups** (e.g., `backend:4000` checking `/health`, and `frontend:3000` checking `/`). |
| **`aws elbv2 describe-target-groups`** | Lists all Target Groups in `us-east-2`. | Discovers the dynamic `k8s-voiceseek-...` Target Groups created by AWS LBC. |
| **`?contains(TargetGroupName,'voiceseek') \|\| contains(TargetGroupName,'k8s-')`** | JMESPath `OR` filter matching either `voiceseek` or `k8s-` prefixed names. | Avoids missing auto-generated Target Group names that truncate the namespace/service name. |
| **`.TargetGroupArn --output text`** | Outputs raw whitespace-separated ARNs with no quotes/JSON brackets. | Required so Bash's `for TG in ...` splits each ARN cleanly. |
| **`aws elbv2 describe-target-health --target-group-arn "$TG"`** | Queries real-time ALB health check results for that specific Target Group. | Shows whether the ALB can actually reach each Pod IP over the VPC network! |
| **`.[Target.Id,Target.Port,TargetHealth.State,TargetHealth.Reason]`** | Displays: **Pod IP** (`10.10.106.250`), **Port** (`4000` / `3000`), **State** (`healthy`!), and **Reason** (`None` when healthy). | Pinpoints the exact broken Pod and exact cause if traffic returns **`502 Bad Gateway`** or **`503 Service Unavailable`**. |

#### 2. Common `TargetHealth.Reason` Values & Exact Fixes

| `State` / `Reason` | Meaning | Typical Fix |
|---|---|---|
| **`healthy` / `None`** | ALB probe returned expected HTTP code. | Ready for live user traffic! |
| **`initial` / `Elb.RegistrationInProgress`** | Newly registered Pod IP still waiting for its first health checks. | Wait ~30–60 seconds and re-run. |
| **`unhealthy` / `Target.ResponseCodeMismatch`** | ALB reached the Pod, but HTTP status didn't match `success-codes` (e.g., Next.js returned `307` redirect while TG expected only `200`). | Check `alb.ingress.kubernetes.io/healthcheck-path` & `success-codes` annotations on the `Service`! |
| **`unhealthy` / `Target.Timeout`** | ALB packets never reached the Pod (no response before timeout). | Check Node/Cluster Security Group inbound rules allow the ALB Security Group on ports `3000` / `4000`. |
| **`unhealthy` / `Target.FailedHealthChecks`** | App returned `5xx` or refused connection. | Check `kubectl logs deploy/backend -n voiceseek-prod`. |

### Common Gotchas & Interview Takeaways

* **ALB `target-type: ip` vs `target-type: instance`:** With `target-type: ip` (AWS VPC CNI on EKS), **`Target.Id` is the Pod's private VPC IP** (matching `kubectl get pods -o wide`) — traffic goes **straight from ALB to the Pod** with zero extra `kube-proxy` / NodePort hop!
* **Per-Service health check annotations:** In Kubernetes `Ingress` with AWS LBC, putting `healthcheck-path: /health` on `Service/backend` and `healthcheck-path: /` on `Service/frontend` ensures each Target Group probes the right route instead of falsely marking one service unhealthy.
