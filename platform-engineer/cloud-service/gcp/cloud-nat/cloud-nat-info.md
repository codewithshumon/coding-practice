# Google Cloud NAT

## Short Summary (TL;DR)
* **What it is:** GCP's software-defined, distributed **outbound-only NAT service** (the GCP equivalent of **AWS/Azure NAT Gateway**)—requires **no VM or gateway appliance** in a public subnet!
* **How it works:** Configured at the **Cloud Router** level for a region/subnet; private GKE nodes, GCE VMs, and Cloud Run Direct VPC Egress traffic get outbound internet access via static/auto-allocated external IPs without any inbound internet exposure.
* **Real-world production use:** Allows private GKE clusters (zero external IPs on nodes) to call external APIs (Stripe, Twilio, OpenAI) with fixed allowlisted egress IPs.
* **Cost:** **`$0.0014/hour/VM`** (up to 32 VMs max cap **`~$32/month`**) + **`$0.045/GB`** data processed + **`~$3–$7/month`** per static external IP (free if idle/auto-allocated depending on usage).

---

## 1. What Is Cloud NAT?
Unlike AWS NAT Gateway (which is a single-AZ bottleneck unless you deploy 3 of them), **Cloud NAT is software-defined and regional across all zones automatically**—no single point of failure!

---

## 2. How Does It Work?
1. Create a **Cloud Router** in your VPC region (`us-central1`).
2. Attach **Cloud NAT** targeting all subnets (or specific GKE subnets) with **Manual Static IPs** (for partner allowlisting) or **Auto-allocated IPs**.
3. Turn on **Private Google Access** on the subnet so GCS/Artifact Registry traffic bypasses Cloud NAT completely (`$0/GB`!).

---

## 3. How It Is Used in Real-World Production Apps
* **Private GKE + Static Partner IPs:** GKE nodes have zero public IPs; external webhooks see only your 2 static Cloud NAT IPs.

---

## 4. What Is the Cost?
* **Gateway Fee:** `$0.0014/hr` per VM instance using it, capped at 32 VMs = **`~$32.85/month` max** (much cheaper than AWS for small 2–3 node dev clusters: 3 nodes ≈ `~$3/month`!).
* **Data Processing:** **`$0.045/GB`** (plus internet egress `~$0.12/GB`).
