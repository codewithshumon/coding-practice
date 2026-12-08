# AWS WAFv2, Rate Limiting & Edge Security Q&A (`voiceseek-prod-waf`)

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Layer-7 Web Application Firewall (WAFv2), Managed Rule Groups, Rate Limiting, Webhook Exclusions, and Production Edge Defense

---

## Q1: What is an AWS WAF, how does it work, explain everything we configured to create `voiceseek-prod-waf` (each rule and choice), how can I easily understand it, and how is it used in real-world production?

### Short Summary

**AWS WAF (Web Application Firewall)** is a **Layer-7 (HTTP/HTTPS) application-layer firewall** that inspects the *actual contents* of web requests — URLs, query parameters, HTTP headers, cookies, and JSON/form request bodies — **before** they reach your Application Load Balancer (`voiceseek-prod-alb`) or EC2 instances.

While **Security Groups** and **Network ACLs** only check **IPs and Ports (Layer 3/4)** (e.g., *"Is this TCP port 443?"*), WAF inspects **what is inside the HTTPS packet (Layer 7)** (e.g., *"Does this POST body contain `<script>alert(1)</script>` or `' OR 1=1--` or Log4j `${jndi:ldap://...}`?"*). For VoiceSeek, we created **`voiceseek-prod-waf`** with **4 AWS-Managed Rule Groups** + **1 custom Rate-Based Rule (`1,500 req / 5 min`, excluding `/webhooks/`)** using **`Build your own pack`** (`~$10/mo` base `$5` + `5` rules `$5`, saving `$43–$49/mo` vs AWS's auto-selected bundles).

---

### Detailed Explanation

#### 1. Easy Mental Model: The Airport Security X-Ray Scanner

Compare all three firewalls you just built in Step 2 using an **Airport / Skyscraper** analogy:

1. **Network ACL (`voiceseek-prod-data-nacl`) = The Building Perimeter Gate (Layer 3/4, Subnet Border)**
   * Only checks which **street/floor IP address** you came from (`10.0.64.0/18`) and what **door number** you are knocking on (`5432`, `6379`).
2. **Security Group (`voiceseek-alb-sg`) = The Lobby Door Bouncer (Layer 3/4, Server/ALB ENI)**
   * Lets anyone carrying a valid Web ticket (`TCP 80` or `443`) enter the Application Load Balancer lobby.
   * **Important limit:** A Security Group **cannot read inside** an HTTPS request! An attacker sending `GET /users?id=1' OR '1'='1` on port `443` passes right through `voiceseek-alb-sg` because port `443` is allowed!
3. **AWS WAF (`voiceseek-prod-waf`) = The Airport X-Ray & Bomb Scanner (Layer 7, HTTP Inspection)**
   * Opens the HTTP suitcase **after TLS decryption at the ALB** and scans:
     * **URL path** (`/api/auth/login`)
     * **Query string** (`?search=<script>...`)
     * **Headers & User-Agent** (`Host: localhost`, `${jndi:...}`)
     * **Cookies & Request Body** (JSON/form SQL injection payloads)
     * **Request Frequency** (how many times one IP hits you in 5 minutes)
   * If it spots a threat, WAF **blocks (`403` / `429`)** at the ALB *before* your Next.js, NestJS, or Go Dialer CPUs waste a single millisecond processing it!

---

#### 2. How AWS WAF Works Under the Hood

1. **TLS Termination First → Deep HTTP Inspection:**
   * When a user hits `https://voiceseek.shumon.site`, your Public ALB (`voiceseek-prod-alb`) terminates TLS (decrypts HTTPS) and hands the HTTP request to AWS WAF (`voiceseek-prod-waf`).
2. **Top-to-Bottom Priority Evaluation (WCU Budget):**
   * WAF evaluates your rules in **ascending priority order**.
   * Each rule costs **WCUs (Web ACL Capacity Units)** — a measure of regex/inspection complexity (`max 5,000 WCUs` per Web ACL; first `1,500 WCUs` included at standard pricing).
   * Your Web ACL uses `700 + 200 + 200 + 25 + 4 = 1,129 WCUs` total.
3. **Actions (`Allow`, `Block`, `Count`, `CAPTCHA`, `Challenge`):**
   * **Terminating (`Block` / `Allow`):** Stops rule evaluation immediately (like `DROP` / `PASS`).
   * **Non-terminating (`Count`):** Logs & increments CloudWatch metrics *without* blocking — critical in real-world production when testing new rules so you don't break real customers ("dry-run mode").

---

#### 3. Explaining Every Single Choice & Rule We Configured in `voiceseek-prod-waf`

##### A. Setup Choices (Cost & Architecture)
* **App Category & Focus (`Enterprise & business applications`, `API & integration services`, `Both API and web`):** Tells AWS you protect both a Next.js Web app and NestJS APIs.
* **Resource Type (`Regional: Application Load Balancer, API Gateway, ...`):**
  * Attaches directly to your Regional Public ALB (`voiceseek-prod-alb`) in `us-east-2` (created in Step 7).
  * *(Why not CloudFront Global yet? Regional WAF on ALB protects ALB directly for APIs, Socket.IO WebSockets, and `/webhooks/*` callbacks without requiring CloudFront first. It is immutable once created.)*
* **Protection Package (`Build your own pack` vs. `Recommended` / `Essential`):**
  * **Huge cost trap avoided:** AWS's default **`Recommended rules for you`** costs `$58–$59/mo` (auto-enables paid Bot Control & Managed DDoS), and **`Essential rules`** costs `$43–$44/mo`.
  * Choosing **`Build your own pack`** (`You build it`) costs just **`$5.00/mo` Web ACL + `$1.00/mo` per rule** (`$10.00/mo` total for 5 rules, prorated hourly at **`~$0.014/hr`**) plus `$0.60 per million requests`.

##### B. The 5 Rules Inside `voiceseek-prod-waf`

| Priority / Rule | Type & WCU | Exact Protection & Why VoiceSeek Needs It |
|---|---|---|
| **`AWS-AWSManagedRulesCommonRuleSet`** *(Core rule set)* | AWS Managed (`700 WCU`) | **OWASP Top 10 Shield:** Blocks Cross-Site Scripting (**XSS** in query/body/headers/URI), Local/Remote File Inclusion (**LFI/RFI** like `../../etc/passwd`), EC2 SSRF attempts against `169.254.169.254` (`EC2MetaDataSSRF_*`), restricted extensions (`.env`, `.git`), and bad bots/no-User-Agent scanners. |
| **`AWS-AWSManagedRulesSQLiRuleSet`** *(SQL database)* | AWS Managed (`200 WCU`) | **SQL Injection Shield:** Blocks SQLi payloads (`UNION SELECT`, `' OR 1=1--`, stacked queries, hex encoding) in query strings, cookies, URI paths, and JSON bodies before they reach NestJS / PostgreSQL. |
| **`AWS-AWSManagedRulesKnownBadInputsRuleSet`** *(Known bad inputs)* | AWS Managed (`200 WCU`) | **Known CVE & Header Exploits:** Blocks **Log4j (`Log4JRCE`)**, Java deserialization RCE, `ReactJSRCE_BODY`, `Host_localhost_HEADER`, and WebDAV `PROPFIND` probes. |
| **`AWS-AWSManagedRulesAmazonIpReputationList`** *(Amazon IP reputation list)* | AWS Managed (`25 WCU`) | **AWS Threat Intelligence Feed:** Automatically blocks IPs known globally by Amazon to belong to botnets, credential-stuffers, and active scanners (`Reconnaissance` & `MaliciousIP`). Drops junk traffic before hitting your EC2s. |
| **`voiceseek-rate-limit-1500`** *(Custom Rate-Based Rule)* | Custom Rate Limit (`4 WCU`) | **L7 Flood & Brute-Force Protection:** Counts requests over a **5-minute sliding window** aggregated by **`Source IP address`**. If any IP exceeds **`1,500` requests in 5 min** (`5 req/sec` average), WAF **Blocks** it automatically — stopping login brute force, API scraping, and HTTP floods. |

##### C. Why We Excluded `/webhooks/` From Rate Limiting (`Scope-down statement`)
* Inside `voiceseek-rate-limit-1500`, we set:
  * **Scope:** `Only consider requests that match criteria` → **`does not match (NOT)`** → **`URI path`** **`Starts with string`** **`/webhooks/`**
* **Why This Saves Production Outages:**
  * Third-party platforms (**Twilio, Telnyx, Stripe**) send call-status and billing callbacks to `/webhooks/telephony` and `/webhooks/stripe` from a **small shared pool of webhook server IPs**.
  * During an outbound calling surge (e.g., 1,000 concurrent calls generating ringing/answered/completed/recording events), Twilio's IP could easily send `> 1,500` requests in 5 minutes!
  * Excluding `/webhooks/` from IP rate limiting ensures real call & payment events are **never dropped**, while NestJS verifies webhook authenticity cryptographically via **HMAC signatures** (`X-Twilio-Signature`, `Stripe-Signature`).

---

#### 4. How AWS WAF Is Used in Real-World Production

1. **Always Roll Out New Rules in `Count` Mode First (Zero False-Positive Outages):**
   * Senior engineers never switch a strict rule straight to `Block` on an active production site without testing. They deploy in **`Count`** mode for 3–7 days, inspect **WAF Sampled Requests** + CloudWatch/Athena logs for false positives (like `SizeRestrictions_BODY` blocking legitimate file uploads or rich-text JSON), add scoped rule overrides, and *then* flip to `Block`.
2. **Handling Large Payloads (`SizeRestrictions_BODY`):**
   * `Core rule set` flags bodies larger than `8 KB` (`SizeRestrictions_BODY`). Production teams either override `SizeRestrictions_BODY` to `Count` for specific upload routes OR upload audio/CSVs directly to **S3 via Pre-Signed URLs** so large files never hit the API/WAF body limit!
3. **Locking Down the Origin ALB Behind CloudFront:**
   * When CloudFront sits in front of your ALB, attackers try to bypass CloudFront+WAF by discovering the ALB's public IP. Production teams attach WAF on **CloudFront** (global edge blocking before AWS bandwidth charges) AND lock `voiceseek-alb-sg` to CloudFront's Managed Prefix List (or verify a secret custom header `X-Origin-Verify` injected by CloudFront and checked in ALB listener rules!).
4. **Incident Response & Geo-Blocking / Virtual Patching:**
   * When a new zero-day CVE drops on Friday night (like Log4Shell or Next.js middleware bypass) before developers can patch code, Security Engineers push a **WAF Custom Rule** in 60 seconds to block the exploit header/path globally ("Virtual Patching").

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — `Source IP` vs. `X-Forwarded-For` Behind CDNs:**
  * When WAF is on **ALB directly** → use **`Source IP address`**.
  * When ALB sits behind **Cloudflare** → TCP `Source IP` is Cloudflare's proxy IP! If you used `Source IP`, WAF would rate-limit **Cloudflare itself** and take down your entire site for all users! You must use **`IP address in header (X-Forwarded-For / CF-Connecting-IP)`** + ensure origin is locked to Cloudflare IPs so headers can't be spoofed.
* **Gotcha 2 — Rule Execution Order Matters:**
  * Put cheap rules (**IP Reputation** `25 WCU`, **Rate Limit** `4 WCU`) **above** expensive regex rules (**Core rule set** `700 WCU`) so floods and known botnets are dropped early.
* **Gotcha 3 — WAF Logs Need an `aws-waf-logs-` Prefix:**
  * If you stream WAF logs to CloudWatch Logs or S3 later (Step 9), AWS **requires** the CloudWatch Log Group or S3 bucket name to start strictly with **`aws-waf-logs-`**!
