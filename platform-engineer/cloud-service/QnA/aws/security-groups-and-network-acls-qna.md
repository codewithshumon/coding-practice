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

---

## Q2: What is a Network ACL, how does it work, why did we create Inbound rules, Outbound rules, and Subnet associations for `voiceseek-prod-data-nacl` (explain each one), how can I easily understand it, and how is it used in real-world production?

### Short Summary

A **Network ACL (Access Control List)** is a **stateless firewall** that operates at the **Subnet border** (rather than at the server/ENI level like a Security Group). Every packet entering or leaving a subnet must pass its NACL rules **in ascending numerical order** (`100`, `110`, ... down to `* DENY`).

Because a Network ACL is **stateless** (it has zero memory of previous packets), allowing a request **Inbound** does **NOT** automatically allow the reply **Outbound** — you must explicitly open both the service port (`5432`, `6379`, `443`) on one side AND the ephemeral reply ports (`1024-65535`) on the other side. In VoiceSeek, we attached `voiceseek-prod-data-nacl` (`acl-022d71b3c353823e8`) to your 3 Isolated Data Subnets (`2a`, `2b`, `2c`) as a **second independent lock** around PostgreSQL and Redis.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Building Floor Guard vs. The Room Bouncer

Use your skyscraper mental model from Q1 and add one layer:

* **Network ACL = The Armed Security Guard at the Floor Elevator Lobby (`Subnet` border)**
  * Checks **everyone** stepping onto or off of Floor 3 (the **Data Subnets**).
  * **Has Amnesia ("Stateless"):** The guard holds a numbered checklist (`100`, `110`, `200`, `* DENY`). When an employee walks **onto** the floor to drop off a file, the guard forgets them 1 second later! When that same employee tries to walk **off** the floor 10 milliseconds later, the guard checks the **Outbound checklist** from scratch.
  * **Only checks ID Badges/Floor Addresses (`CIDR IP ranges`), NOT job titles (`sg-...`).**
* **Security Group (`voiceseek-db-sg`) = The Keycard Lock on the Vault Door (`ENI` / RDS / Redis)**
  * Checks **Job Badges (`sg-...`)** and **remembers** who walked in (**"Stateful"**).
* **Why have BOTH?**
  * If a careless engineer accidentally leaves the **Vault Door (`voiceseek-db-sg`)** unlocked (`0.0.0.0/0`) during an incident, the **Floor Guard (`voiceseek-prod-data-nacl`)** still blocks strangers from ever stepping onto the Data floor!

---

#### 2. How a Network ACL Works Under the Hood

1. **Subnet-Level Enforcement:**
   * Every subnet in a VPC must belong to **1 Network ACL** (if you don't create a custom one, it uses the VPC's Default NACL which allows everything).
   * Traffic **within the same subnet** (e.g., `10.0.160.10` → `10.0.160.20`) does **not** cross the subnet boundary, so NACL rules don't filter intra-subnet traffic — only traffic entering or leaving a subnet (`2a` ↔ `2b`, or Private App → Data).
2. **Stateless Evaluation (No Connection Memory):**
   * Inbound checklist is evaluated when a packet **enters** the subnet.
   * Outbound checklist is evaluated independently when a packet **leaves** the subnet.
3. **Top-to-Bottom Ordered Evaluation (First Match Wins!):**
   * AWS checks Rule `100`, then `110`, then `120`... and **stops immediately at the first rule that matches**.
   * If you put `Rule 50 DENY 10.0.64.5/32` above `Rule 100 ALLOW 10.0.64.0/18`, that one IP is blocked even though `Rule 100` allows the subnet!
   * Anything that matches no numbered rule hits the uneditable **`*` (`DENY All traffic 0.0.0.0/0`)** at the bottom.

---

#### 3. Explaining Every Inbound Rule, Outbound Rule, and Subnet Association We Created (`acl-022d71b3c353823e8`)

##### A. Inbound Rules (`9` total) — Traffic **Entering** the Data Subnets

| Rule # | Port / Type | Source CIDR | Why We Created It |
|---|---|---|---|
| **`100`** | `PostgreSQL (5432)` | `10.0.64.0/18` *(Private App `2a` + `2b`)* | Lets Backend (`NestJS`) and Dialer (`Go`) EC2s in AZs `2a` (`10.0.64.0/19`) and `2b` (`10.0.96.0/19`) connect to RDS / RDS Proxy on port `5432`. |
| **`110`** | `PostgreSQL (5432)` | `10.0.128.0/19` *(Private App `2c`)* | Same for Private App EC2s running in AZ `2c` (`10.0.128.0/19`). Without this separate rule, AZ `2c` servers would fail every DB query! |
| **`120`** | `Custom TCP 6379` | `10.0.64.0/18` *(Private App `2a` + `2b`)* | Lets Backend and Dialer EC2s in `2a` + `2b` connect to ElastiCache Redis (`6379`). |
| **`130`** | `Custom TCP 6379` | `10.0.128.0/19` *(Private App `2c`)* | Lets Backend and Dialer EC2s in `2c` connect to ElastiCache Redis (`6379`). |
| **`200`** | `All traffic` | `10.0.160.0/20` *(Data `2a` + `2b`)* | Lets Data subnets `2a` (`10.0.160.0/21`) and `2b` (`10.0.168.0/21`) talk freely across AZs for RDS Multi-AZ sync replication, RDS Proxy ↔ RDS, and Redis cluster sync. |
| **`210`** | `All traffic` | `10.0.176.0/21` *(Data `2c`)* | Lets Data subnet `2c` participate in cross-AZ replication / Read Replica streaming with `2a` and `2b`. |
| **`300`** | `Custom TCP 1024-65535` | `10.0.64.0/18` *(Private App `2a` + `2b`)* | **Return traffic rule!** When RDS Proxy in Data subnets calls Secrets Manager / KMS PrivateLink endpoints (`443` in Private App `2a`/`2b`), replies arrive back inbound on random ephemeral ports `1024-65535`. |
| **`310`** | `Custom TCP 1024-65535` | `10.0.128.0/19` *(Private App `2c`)* | **Return traffic rule** for PrivateLink `443` endpoints in `2c`. |
| **`*`** | `All traffic` | `0.0.0.0/0` | Built-in **DENY**: drops Public Subnets (`10.0.0.0/18`), Internet (`0.0.0.0/0`), and any unexpected ports (like SSH `22` or HTTP `80`). |

##### B. Outbound Rules (`7` total) — Traffic **Leaving** the Data Subnets

| Rule # | Port / Type | Destination CIDR | Why We Created It |
|---|---|---|---|
| **`100`** | `Custom TCP 1024-65535` | `10.0.64.0/18` *(Private App `2a` + `2b`)* | **Return traffic rule!** When Backend/Dialer connects to `5432` or `6379`, its client socket listens on an ephemeral port (`1024-65535`). Because NACLs are stateless, without this rule RDS/Redis replies can't leave the Data subnet! |
| **`110`** | `Custom TCP 1024-65535` | `10.0.128.0/19` *(Private App `2c`)* | **Return traffic rule** back to Backend/Dialer EC2s in AZ `2c`. |
| **`200`** | `All traffic` | `10.0.160.0/20` *(Data `2a` + `2b`)* | Allows outbound cross-AZ database/Redis replication toward Data `2a` + `2b`. |
| **`210`** | `All traffic` | `10.0.176.0/21` *(Data `2c`)* | Allows outbound cross-AZ database/Redis replication toward Data `2c`. |
| **`300`** | `HTTPS (443)` | `10.0.64.0/18` *(Private App `2a` + `2b`)* | Allows RDS Proxy in Data subnets to call Secrets Manager & KMS PrivateLink endpoints (`443`) in `2a` + `2b`. |
| **`310`** | `HTTPS (443)` | `10.0.128.0/19` *(Private App `2c`)* | Allows RDS Proxy to call PrivateLink endpoints (`443`) in `2c`. |
| **`*`** | `All traffic` | `0.0.0.0/0` | Built-in **DENY**: blocks any outbound data exfiltration toward Public Subnets or the Internet. |

##### C. Subnet Associations (`3` Data Subnets Only)

* We associated `voiceseek-prod-data-nacl` **ONLY** with:
  * `voiceseek-prod-data-2a` (`subnet-04dfe9d7b0583d601` — `10.0.160.0/21`)
  * `voiceseek-prod-data-2b` (`subnet-084636d4c442ee0a0` — `10.0.168.0/21`)
  * `voiceseek-prod-data-2c` (`subnet-0a2bd369b8b84563d` — `10.0.176.0/21`)
* We deliberately left all 3 **Public** and 3 **Private App** subnets on the VPC **Default NACL** (`acl-02e77f41d2dbf725b` — `Allow All`), because those tiers talk to millions of unpredictable public internet IPs and external telephony/AI webhooks where stateless ephemeral NACL rules are hard to maintain without breaking apps.

---

#### 4. How Network ACLs Are Used in Real-World Production

1. **Compliance & Defense-in-Depth for Crown-Jewel Subnets (PCI-DSS / HIPAA / SOC 2):**
   * Auditors love subnet-level NACLs around Database/Cardholder Data Environments because they provide a **second, independent firewall layer** outside Security Groups.
2. **Emergency IP / Botnet Blackholing (Fast Incident Response):**
   * Unlike Security Groups (which **cannot** write a `DENY` rule!), NACLs **support explicit `DENY` rules**. If a single abusive IP or scanner subnet (`203.0.113.55/32`) is flooding an endpoint or hitting a resource directly, SOC/DevOps engineers drop `Rule 10 DENY 203.0.113.55/32` into the Public Subnet NACL to cut it off at the VPC subnet border in seconds.
3. **Subnets Without Strict SG Enforcement (e.g., Transit Gateway / VPN / Peering):**
   * When traffic crosses VPC peering or AWS Transit Gateway between different teams/accounts, teams sometimes use NACLs on subnet boundaries to restrict which CIDR ranges can talk across accounts.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Forgetting Ephemeral Ports (`1024-65535`):** The #1 production outage when enabling custom NACLs is allowing `Inbound 5432` and forgetting `Outbound 1024-65535` (stateless return path!).
* **Gotcha 2 — AWS 20-Rule Soft Limit:** Default limit is **20 Inbound + 20 Outbound rules per NACL** (adjustable up to 40). That is why aggregating `2a` (`10.0.64.0/19`) + `2b` (`10.0.96.0/19`) into **`10.0.64.0/18`** saved rule slots!
* **Gotcha 3 — Leaving Rule Numbers Tight (`1, 2, 3` instead of `100, 110, 120`):** Always increment by `10` or `100` so you have room to insert an emergency `DENY` rule above an `ALLOW` rule later.
* **Gotcha 4 — Associating Subnets Before Adding Rules:** Always configure Inbound + Outbound rules *first*, then associate subnets *last* so the default `* DENY` doesn't cause downtime.
