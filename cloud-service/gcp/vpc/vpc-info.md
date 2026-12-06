# Google Cloud VPC (Virtual Private Cloud)

## Short Summary (TL;DR)
* **What it is:** GCP's software-defined **global virtual network** (the GCP equivalent of **AWS VPC** / **Azure VNet**)—unlike AWS/Azure, a single GCP VPC spans **all regions globally** while Subnets are regional!
* **How it works:** You create custom-mode **Regional Subnets** (e.g., `us-central1` `10.10.0.0/20` with secondary CIDR ranges for GKE Pods & Services), **VPC Firewall Rules** (tag/Service-Account-based!), **Private Google Access**, and **Private Service Connect (PSC)**.
* **Real-world production use:** Shared VPC architecture where a central `Host Project` owns the network & firewall rules and `Service Projects` (`dev`, `staging`, `prod`) deploy GKE/Cloud Run/Cloud SQL into it securely.
* **Cost:** **VPC, Subnets, Firewall Rules, and Private Google Access are `$0.00` (free!)**; you pay for **Cloud NAT (`~$32/mo` + `$0.045/GB`)**, **Cross-Zone/Cross-Region traffic (`$0.01–$0.02/GB`)**, and **Private Service Connect** endpoints.

---

## 1. What Makes GCP VPC Unique?
In AWS and Azure, a VPC/VNet is trapped inside **1 region** (you need VPC Peering/Transit Gateway to connect regions). In GCP, **1 VPC is global**—a GKE cluster in `us-central1` and a VM in `europe-west1` in the same VPC talk over private IPs natively!

---

## 2. How Does It Work?
1. **Custom Mode Subnets:** Always disable Auto Mode; create explicit regional subnets + secondary ranges (`pods`, `services`) for GKE VPC-native routing.
2. **Service-Account Firewall Rules:** Instead of only IP CIDRs, GCP Firewalls can allow traffic *"from Service Account `alb-sa` to Service Account `api-sa` on port `3000`"*.
3. **Private Google Access:** Lets private VMs/GKE nodes with **zero public IPs** reach Artifact Registry, GCS, and Secret Manager over Google's internal network for free.

---

## 3. How It Is Used in Real-World Production Apps
* **Shared VPC (`Host` + `Service` Projects):** Security/Network team controls the `Host Project` VPC and firewalls; app teams deploy GKE/Cloud SQL into `prod` Service Projects without being able to weaken firewalls.

---

## 4. What Is the Cost?
* **VPC, Subnets, Firewall Rules, Routes, Private Google Access:** **`$0.00` (Free)**.
* **Cross-Zone Egress (same region):** `$0.01/GB`.
* **Cross-Region Egress (e.g., US $\rightarrow$ EU):** `$0.01–$0.08/GB`.
* **VPC Flow Logs:** `$0.50/GB` ingested into Cloud Logging.
