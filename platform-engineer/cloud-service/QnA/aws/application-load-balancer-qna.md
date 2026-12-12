# AWS Application Load Balancer (ALB) & Path Routing Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Public & Internal Application Load Balancers (`voiceseek-prod-alb`, `voiceseek-dialer-internal-alb`), ACM SSL/TLS Termination, HTTP-to-HTTPS Redirect, and Layer-7 Path-Based Routing

---

## Q1: What is an Application Load Balancer (ALB), how does it work, explain everything we configured for `voiceseek-prod-alb` and `voiceseek-dialer-internal-alb`, how can I easily understand it, and how is it used in real-world production?

### Short Summary

An **Application Load Balancer (ALB)** is a **Layer-7 (HTTP/HTTPS) reverse proxy and traffic router** managed by AWS. It sits in front of your Auto Scaling Groups (`frontend`, `backend`, `dialer`), terminates HTTPS TLS encryption using your **ACM certificate** (`shumon.site` / `*.shumon.site`), passes requests through **AWS WAF** (`voiceseek-prod-waf`), and routes each URL path (`/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health`, or `/`) to the exact healthy EC2 tier that should handle it.

For VoiceSeek, we built **two ALBs**:
1. **`voiceseek-prod-alb` (Public / Internet-facing):** Lives in Public Subnets (`2a/2b/2c`), handles all user/webhook traffic over `HTTPS:443` (and redirects `HTTP:80 → 301 HTTPS:443`), protected by `voiceseek-prod-waf`, and splits traffic between **Backend** and **Frontend**.
2. **`voiceseek-dialer-internal-alb` (Internal / Private-only):** Lives strictly in Private App Subnets (`2a/2b/2c`) with no public IP, letting Backend EC2 instances talk cleanly to Dialer EC2 instances over `HTTP:8080` inside the VPC.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Hotel Reception Desk + Internal Intercom

Imagine VoiceSeek as a **3-department hotel**:
* **Public ALB (`voiceseek-prod-alb`) = The Main Front Lobby Receptionist**
  * Every guest arrives at one front address (`https://voiceseek.shumon.site`).
  * First, **HTTPS TLS** checks the guest's encrypted badge, and **WAF** scans their luggage.
  * If a guest came through the unencrypted side door (`HTTP:80`), the receptionist politely sends them straight to the secure front door (`301 Redirect → HTTPS:443`).
  * Then the receptionist looks at **where they want to go**:
    * Looking for `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, or `/health`? → Sends them to the **Backend Team (`voiceseek-backend-tg`)**.
    * Looking for anything else (`/`, `/login`, `/dashboard`, JS/CSS)? → Sends them to the **Frontend Team (`voiceseek-frontend-tg`)**.
* **Internal Dialer ALB (`voiceseek-dialer-internal-alb`) = The Staff-Only Back-Office Intercom**
  * Guests outside on the street **cannot** walk up to the Dialer department (`Internal` scheme = private VPC IPs only, `voiceseek-internal-alb-sg` only accepts `8080` from `voiceseek-backend-sg`).
  * Only the Backend team calls the Dialer via its internal DNS (`internal-voiceseek-dialer-internal-alb-612972291.us-east-2.elb.amazonaws.com:8080`). Even if Dialer scales from 1 EC2 to 3 EC2s, Backend keeps calling that **one fixed internal ALB DNS**.

---

#### 2. How ALB Works Under the Hood

1. **Multi-AZ ALB Nodes (`Public 2a/2b/2c` or `Private App 2a/2b/2c`):**
   * An ALB is not 1 VM — AWS runs managed proxy nodes across all 3 Availability Zones (`3.129.186.13`, `52.14.247.32`, `3.149.72.184`) and scales them automatically under traffic spikes.
2. **Listeners (`HTTP:80`, `HTTPS:443`, `HTTP:8080`):**
   * A **Listener** checks incoming connection protocol + port (`Port 443` with ACM cert `e6fc8712-45f4-45dc-8948-db01464c5246` and TLS policy `ELBSecurityPolicy-TLS13-1-2-2021-06`).
   * **TLS Termination:** The ALB decrypts HTTPS at the edge using the ACM private key, then sends plain HTTP over the private VPC network (`10.0.x.x`) to your EC2 Nginx (`:3000` or `:4000`). That saves EC2 CPU and eliminates managing SSL certificates inside EC2!
3. **Priority-Ordered Listener Rules:**
   * Rules on a Listener are evaluated from lowest priority number (`10`) down to **`Default`** (last).
   * In `voiceseek-prod-alb` (`HTTPS:443`):
     * **Priority `10` (`route-to-backend-api`):** `Path is /api/v1/* OR /webhooks/* OR /socket.io/* OR /health` → Forward to **`voiceseek-backend-tg`** (with stickiness `3600s`).
     * **Default rule:** Forward everything else → **`voiceseek-frontend-tg`**.
4. **`X-Forwarded-*` Headers:**
   * ALB automatically attaches `X-Forwarded-For` (real client IP), `X-Forwarded-Proto: https`, and `X-Forwarded-Port: 443` so Backend/Frontend know the real user IP and that the original request was HTTPS.

---

#### 3. Explaining Everything We Configured on Both ALBs

| Setting | `voiceseek-prod-alb` (Public) | `voiceseek-dialer-internal-alb` (Internal) | Why We Set It That Way |
|---|---|---|---|
| **Scheme** | `Internet-facing` | `Internal` | Frontend + Public API + Twilio/Stripe webhooks come from the internet; Dialer is internal-only. |
| **Subnets** | Public `2a`, `2b`, `2c` | Private App `2a`, `2b`, `2c` | Public ALB needs an Internet Gateway (`IGW`) route; Internal ALB stays completely off the public internet. |
| **Security Group** | `voiceseek-alb-sg` (`80`, `443` from `0.0.0.0/0`) | `voiceseek-internal-alb-sg` (`8080` from `voiceseek-backend-sg` only) | Enforces least privilege so nobody outside Backend can even TCP-connect to Dialer. |
| **Listeners** | `HTTP:80 → 301 HTTPS:443`; `HTTPS:443` | `HTTP:8080` | Forces 100% encrypted traffic on public edge; avoids internal cert overhead inside private VPC. |
| **ACM Certificate** | `shumon.site` / `*.shumon.site` (RSA 2048) | None | Single wildcard cert covers `voiceseek.shumon.site` and auto-renews via Namecheap CNAME (`_04431f5d025a...`). |
| **WAF Integration** | `voiceseek-prod-waf` attached | None | Inspects and blocks SQLi/XSS/floods on public traffic before it hits Backend/Frontend. |

---

#### 4. How ALBs Are Used in Real-World Production

1. **Single-Domain Path Routing (Zero CORS Headaches):**
   * Routing `/` to Frontend and `/api/v1/*` + `/socket.io/*` to Backend under **one domain** (`https://voiceseek.shumon.site`) eliminates browser cross-origin preflight overhead and simplifies cookies (`SameSite=Lax`).
2. **Never Hardcode ALB IPs:**
   * AWS periodically scales and swaps ALB IPs behind the scenes (`voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com`). Production DNS always uses a **CNAME** (for subdomains like `voiceseek.shumon.site`) or **Route 53 Alias / ANAME** (for apex `@`).
3. **Idle Timeout & Long-Lived Connections:**
   * Default ALB idle timeout is `60s`. For WebSockets (`socket.io`), streaming AI responses, or large uploads, teams tune `Idle timeout` (e.g., `120–300s`) and keep Backend HTTP keep-alive timeout **slightly higher** than ALB's (`65s` > `60s`) to prevent random `502 Bad Gateway` race conditions.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — ALB vs. NLB:**
  * **ALB (Layer 7)** understands URL paths, headers, cookies, HTTP redirects, and WAF.
  * **NLB (Layer 4)** only sees TCP/UDP packets (sub-millisecond latency, static IPs, non-HTTP protocols like raw SIP/RTP or Postgres).
* **Gotcha 2 — Recreating an ALB Changes Its DNS Name:**
  * Every ALB gets a unique random suffix (`voiceseek-prod-alb-19195851...` vs old `voiceseek-prod-alb-1014916095...`). Deleting and recreating an ALB requires updating your DNS CNAME!
