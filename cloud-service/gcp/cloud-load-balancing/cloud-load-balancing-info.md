# Google Cloud Load Balancing

## Short Summary (TL;DR)
* **What it is:** GCP's software-defined, **globally distributed Layer-7 & Layer-4 load balancing** suite (the GCP equivalent of **AWS ALB + NLB**)—provides a **single global Anycast IP** that can route users to GKE/Cloud Run across multiple regions!
* **How it works:** Users hit one global Anycast IP (`34.x.x.x`) at Google's nearest Edge PoP; the **Global External Application Load Balancer** terminates TLS (with **Google-managed SSL certs**), enforces **Cloud Armor WAF**, and routes `/node`, `/python`, `/go` to GKE NEGs (Network Endpoint Groups) or Cloud Run Serverless NEGs.
* **Real-world production use:** Powers GKE **Gateway API / Ingress** and Cloud Run custom domains with global multi-region failover and zero pre-warming needed for 1M+ RPS spikes.
* **Cost:** **`$0.025/hour` (`~$18/month`)** for up to 5 forwarding rules + **`$0.008/GB`** data processed (plus standard internet egress).

---

## 1. What Is Cloud Load Balancing?
Unlike AWS ALB (which is regional and requires DNS/Route 53 to span regions), GCP's **Global External Application Load Balancer** gives you **1 single global IP address** backed by Google's global fiber network.

---

## 2. How Does It Work?
1. **Anycast Frontend + Google-Managed SSL:** Automatically issues and renews TLS certificates (`Certificate Manager`).
2. **URL Map + Backend Services:** Routes `/api/*` $\rightarrow$ GKE `backend-neg` (directly to Pod IPs via Container-Native Load Balancing) and `/static/*` $\rightarrow$ GCS Bucket + Cloud CDN.
3. **Auto Multi-Region Failover:** If `us-central1` GKE fails health checks, traffic shifts to `europe-west1` automatically with zero DNS TTL delay.

---

## 3. How It Is Used in Real-World Production Apps
* **GKE Gateway API:** Standard Kubernetes `Gateway` + `HTTPRoute` manifests automatically provision the Global ALB + Cloud Armor + Managed Certs.

---

## 4. What Is the Cost?
* **Forwarding Rules (up to 5 rules):** `$0.025/hour` (**`~$18.25/month`**); `$0.01/hr` per extra rule.
* **Data Processed:** `$0.008/GB` inbound/processed + standard GCP internet egress (`~$0.08–$0.12/GB`).
