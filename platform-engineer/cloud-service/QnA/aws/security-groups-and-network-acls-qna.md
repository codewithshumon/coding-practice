# AWS Security Groups & Network ACLs Q&A (`voiceseek-prod-vpc`)

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Virtual Firewalls, Chained Security Groups, Stateful vs. Stateless Filtering, and Real-World Production Micro-Segmentation

---

## Q1: What is a Security Group, how does it work, why did we create these 7 Security Groups (explain each one), how can I easily understand it, and how is it used in real-world production?

### Short Summary

A **Security Group (SG)** is a **stateful virtual firewall** attached directly to an **AWS network interface (ENI)** — the virtual "network card" of an EC2 instance, Load Balancer, RDS database, RDS Proxy, Redis cluster, or VPC Endpoint.

Instead of hardcoding fragile private IP addresses (which constantly change when Auto Scaling adds or terminates EC2 servers), AWS lets Security Groups **reference other Security Group IDs** (`sg-...`). We created **7 chained Security Groups** in Step 2 (plus `voiceseek-vpce-sg` in Step 1) so every tier in VoiceSeek only accepts traffic from the exact previous tier on the exact required port, with **zero SSH (port 22)** anywhere.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Hotel Keycard + VIP Door Bouncer

Imagine a high-security bank or 7-floor corporate skyscraper (`voiceseek-prod-vpc`):

* **The Street Gate (`voiceseek-alb-sg`):** A bouncer at the main lobby entrance lets anyone from the street (`0.0.0.0/0`) walk into the lobby if they are here for **Web (`80` / `443`)**.
* **Keycard Badges (Security Group IDs `sg-...`):** Every employee inside gets a **color-coded security badge** (SG ID) instead of a fixed desk IP address. Even if 10 new Backend employees are hired in 2 minutes (Auto Scaling), they automatically receive the exact same Backend badge (`sg-059f3405bc4294f68`).
* **The "VIP Door Bouncer" Rule (How SG Chaining Works):**
  * The **Database Vault Door (`voiceseek-db-sg`)** doesn't ask *"What is your IP address?"* — it asks: *"Are you wearing the **RDS Proxy badge**, **Backend badge**, or **Dialer badge**?"*
  * Even if a hacker breaks into the Lobby (`ALB`) or Frontend floor (`voiceseek-frontend-sg`), they **still don't have the right badge**, so the Database Vault door slams shut at the network layer!
* **What does "Stateful" mean in simple words?**
  * If the bouncer lets a customer **IN** the door (Inbound allowed), the bouncer remembers them and **automatically lets them back OUT** when they leave — you don't need a separate rule to let replies go back out.
  * Conversely, if **your server** walks **OUT** to call Stripe or Secrets Manager (Outbound allowed), the bouncer remembers and **automatically lets the response back IN**.

---

#### 2. How a Security Group Actually Works Under the Hood (AWS Hyperplane / Nitro)

1. **ENI-Level Enforcement (Not Inside Linux):**
   * An SG runs at the **AWS VPC / Nitro hypervisor network layer** *before* a packet even touches your EC2 Linux kernel (`iptables`/`nftables` is not involved).
   * Even if someone turns off a firewall inside Ubuntu/Amazon Linux, the AWS Security Group still drops unauthorized packets outside the VM.
2. **Allow-Only Rules (Implicit Deny):**
   * You **cannot** write a `DENY` rule inside a Security Group. Everything is **denied by default** unless an `Allow` rule matches.
   * Rules are evaluated together as a union (not top-to-bottom order like NACLs).
3. **Stateful Connection Tracking:**
   * AWS tracks active flows (`Source IP + Source Port + Dest IP + Dest Port + Protocol`) in a state table at the ENI.
   * Allowed Inbound request → return Outbound packet is auto-allowed (even if Outbound rules are empty).
   * Allowed Outbound request → return Inbound packet is auto-allowed (even if Inbound rules are empty).
4. **Dynamic SG-to-SG Resolution:**
   * When you set `Source = sg-0be08d107addfaed4` on `voiceseek-dialer-sg`, AWS automatically tracks the private IPs of every ENI carrying `sg-0be08d107addfaed4` across all AZs (`2a`, `2b`, `2c`) in real time.

---

#### 3. Why We Created These 7 Security Groups (And Exactly What Each One Does)

Here is your full VoiceSeek production traffic chain from the Internet down to PostgreSQL & Redis:

```text
Internet (0.0.0.0/0)
   │  TCP 80 / 443
   ▼
[1] voiceseek-alb-sg (sg-06c3439b0bb22f5bf) — Public ALB
   ├── TCP 3000 ──▶ [2] voiceseek-frontend-sg (sg-07c9203d516c66299) — Next.js EC2s
   │                      │  TCP 4000 (SSR calls Backend)
   │                      ▼
   └── TCP 4000 ──▶ [3] voiceseek-backend-sg (sg-059f3405bc4294f68) — NestJS API EC2s
                          │  TCP 8080              │                  │
                          ▼                        │                  │
                    [4] voiceseek-internal-alb-sg  │                  │
                        (sg-0be08d107addfaed4)     │                  │
                          │  TCP 8080              │                  │
                          ▼                        │                  │
                    [5] voiceseek-dialer-sg ───────┼──────────────────┤
                        (sg-02ae6cbef7145be1c)     │                  │
                                                   ▼                  │
                                             TCP 5432                 │
                                       [6] voiceseek-rds-proxy-sg     │
                                           (sg-02d2b89ba4a2ac1c9)     │
                                                   │  TCP 5432        │  TCP 5432 / 6379
                                                   ▼                  ▼
                                       [7] voiceseek-db-sg (sg-0b9cabe5954c8ba2b)
                                           RDS PostgreSQL (:5432) + ElastiCache Redis (:6379)
```

*(Bonus from Step 1: `voiceseek-vpce-sg` `sg-0d06c7efc32cf6510` allows `TCP 443` from `10.0.0.0/16` to your 6 PrivateLink Interface Endpoints.)*

Let's break down **all 7 Security Groups** individually:

| # | SG Name & ID | Attached To | Inbound Allowed | Why It Exists (Zero-Trust Role) |
|---|---|---|---|---|
| **1** | **`voiceseek-alb-sg`** (`sg-06c3439b0bb22f5bf`) | Public Application Load Balancer (in Public Subnets) | `HTTP 80`, `HTTPS 443` from `0.0.0.0/0` *(later can lock to CloudFront Prefix List)* | The **only public-facing door** in your entire VPC. Redirects HTTP→HTTPS, terminates TLS certificates, and attaches AWS WAF. |
| **2** | **`voiceseek-frontend-sg`** (`sg-07c9203d516c66299`) | Next.js EC2 ASG (in Private App Subnets) | `TCP 3000` **ONLY** from `voiceseek-alb-sg` | Ensures nobody on the internet (or even other internal tiers) can bypass the Public ALB/WAF to hit Next.js directly on port `3000`. Has **no DB access** and **no SSH**. |
| **3** | **`voiceseek-backend-sg`** (`sg-059f3405bc4294f68`) | NestJS API + Socket.IO EC2 ASG (in Private App Subnets) | `TCP 4000` **ONLY** from `voiceseek-alb-sg` and `voiceseek-frontend-sg` | Allows browsers/webhooks (via ALB) and Next.js SSR (`frontend-sg`) to reach the NestJS API on `:4000`, while blocking the Dialer or unknown hosts from calling Backend endpoints. |
| **4** | **`voiceseek-internal-alb-sg`** (`sg-0be08d107addfaed4`) | Internal ALB (in Private App Subnets) | `TCP 8080` **ONLY** from `voiceseek-backend-sg` | Protects the private Internal ALB that balances load across Go Dialer EC2 instances. Neither the public ALB nor Frontend can see or call the Internal ALB. |
| **5** | **`voiceseek-dialer-sg`** (`sg-02ae6cbef7145be1c`) | Go Dialer EC2 ASG (in Private App Subnets) | `TCP 8080` **ONLY** from `voiceseek-internal-alb-sg` | Forces all traffic destined for the Go Dialer to go through the Internal ALB for health checks and load balancing — even Backend instances cannot bypass the Internal ALB to hit a single Dialer VM directly. |
| **6** | **`voiceseek-rds-proxy-sg`** (`sg-02d2b89ba4a2ac1c9`) | AWS RDS Proxy (in Data / Private App Subnets) | `PostgreSQL 5432` **ONLY** from `voiceseek-backend-sg` & `voiceseek-dialer-sg` | Protects the database connection pooler. Frontend is completely blocked from even reaching the proxy layer. |
| **7** | **`voiceseek-db-sg`** (`sg-0b9cabe5954c8ba2b`) | RDS PostgreSQL Multi-AZ & ElastiCache Redis (in Isolated Data Subnets) | `TCP 5432` from `rds-proxy-sg`, `backend-sg`, `dialer-sg`; `TCP 6379` from `backend-sg`, `dialer-sg` | Guards the crown-jewel data layer. Only authorized backend/dialer/proxy badges can talk to Postgres (`5432`) or Redis (`6379`). |

---

#### 4. How Security Groups Are Used in Real-World Production

1. **Zero-Trust Micro-Segmentation (Blast Radius Containment):**
   * If an attacker exploits a zero-day RCE vulnerability inside your Next.js Frontend (`voiceseek-frontend-sg`), they **cannot**:
     * Connect to PostgreSQL (`5432`) or Redis (`6379`) — blocked by `voiceseek-rds-proxy-sg` and `voiceseek-db-sg`.
     * Connect to the Go Dialer (`8080`) — blocked by `voiceseek-internal-alb-sg` and `voiceseek-dialer-sg`.
     * SSH laterally to any other server — port `22` is closed across all 7 SGs.
2. **Zero Static IPs in Firewalls (Auto Scaling Compatibility):**
   * In Auto Scaling Groups (`ec2/`), instances spawn and terminate constantly across `us-east-2a/2b/2c`. Referencing `sg-...` instead of IPs means firewalls automatically adapt with **zero manual edits**.
3. **One SG Per Role / Service (Never Share One Giant "App SG"):**
   * Beginners often put Frontend, Backend, Dialer, and RDS into one `"allow-all-internal"` Security Group. Real-world teams create **one dedicated SG per microservice/tier** so least privilege is enforced mathematically.
4. **CloudFront / Origin Locking in Production:**
   * When CloudFront sits in front of the Public ALB, production teams replace `0.0.0.0/0` on `voiceseek-alb-sg` with the **AWS Managed Prefix List for CloudFront (`com.amazonaws.global.cloudfront.origin-facing`)** so hackers cannot bypass CloudFront + WAF by hitting the ALB DNS/IP directly.
5. **Zero-SSH Posture (`0` Port 22 Rules):**
   * Real-world production instances never open port `22` (`0.0.0.0/0` or even VPN CIDRs if avoidable). Engineers use **AWS SSM Session Manager** (outbound `443` over PrivateLink VPC endpoints) with full IAM audit logs and session recording to S3/CloudWatch.
6. **Continuous Drift & Compliance Auditing:**
   * Tools like **AWS Config**, **AWS Security Hub**, and **Terraform** continuously alert or auto-remediate if anyone opens `0.0.0.0/0` on `22`, `3389`, `5432`, or `6379`.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Security Group vs. Network ACL (Classic Interview Question):**
  | Feature | Security Group | Network ACL (NACL) |
  |---|---|---|
  | **Level** | ENI / Resource level | Subnet level |
  | **State** | **Stateful** (return traffic auto-allowed) | **Stateless** (must allow Inbound + Outbound ephemeral `1024-65535`) |
  | **Rules** | Allow only (implicit deny) | Allow **and** explicit Deny |
  | **Evaluation** | All rules evaluated together | Evaluated in rule-number order (`100`, `110`, ... `*`) |
  | **Targets** | Supports `sg-...` IDs, CIDRs, Prefix Lists | Supports **CIDRs only** (no `sg-...` references) |
* **Gotcha 2 — Same-SG Self-Referencing Rule:**
  * Two instances sharing the *same* Security Group (e.g., two Backend EC2s in `voiceseek-backend-sg`) **cannot** talk to each other unless you explicitly add an Inbound rule allowing the SG itself (`Source = voiceseek-backend-sg`). *(Required for Redis cluster nodes, Kafka brokers, or peer-to-peer microservices—not needed between VoiceSeek tiers because we chained distinct SGs.)*
* **Gotcha 3 — Default Security Group Trap:**
  * Every VPC auto-creates a `default` SG that allows `All traffic` from itself (`self`). Never attach the VPC `default` SG to production resources; best practice is to delete all rules from the `default` SG so any accidental attachment blocks traffic.
* **Gotcha 4 — Rules Limit Per ENI:**
  * AWS defaults to **5 Security Groups per ENI** and **60 inbound + 60 outbound rules per SG** (combined max ~1,000 rules per ENI; quota adjustable). Consolidating RDS + Redis into `voiceseek-db-sg` or cleanly chaining 1 SG per tier keeps you well under AWS quotas.
