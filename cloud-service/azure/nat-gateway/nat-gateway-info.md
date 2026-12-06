# Azure NAT Gateway

## Short Summary (TL;DR)
* **What it is:** Azure's managed outbound-only internet gateway (the Azure equivalent of **AWS NAT Gateway**) providing static, predictable outbound Public IPs for private VNet subnets.
* **How it works:** Attached directly to one or more private subnets (including AKS subnets); all outbound internet traffic from Pods/VMs uses the NAT Gateway's **Public IP(s)** instead of random Azure Load Balancer SNAT ports.
* **Real-world production use:** Eliminates **SNAT port exhaustion** in high-traffic AKS clusters and gives external partners/APIs a fixed outbound IP allowlist.
* **Cost:** **`$0.045/hour` (`~$32.85/month`) per NAT Gateway** + **`$0.045/GB`** data processed + **`~$3.65/month`** per attached Public IP.

---

## 1. What Is Azure NAT Gateway?
In Azure, if private AKS nodes use a Standard Load Balancer for outbound traffic, they share limited SNAT ports and can suffer **SNAT port exhaustion** under heavy API calls. **Azure NAT Gateway** solves this with 64,512 SNAT ports per Public IP (up to 16 IPs).

---

## 2. How Does It Work?
1. Create a NAT Gateway + Public IP (or IP Prefix) in a region (can be Zonal or Zone-Redundant).
2. Attach it directly to your AKS/VM subnets—no Route Table edits needed!
3. Every outbound connection uses that static Public IP, while all inbound internet traffic is blocked.

---

## 3. How It Is Used in Real-World Production Apps
* **Mandatory for Production AKS:** Recommended by Microsoft for all production AKS clusters making external API/webhook calls so Pods never hit SNAT timeouts.
* **Partner IP Allowlisting:** Give third-party payment/telecom APIs your NAT Gateway Public IP.

---

## 4. What Is the Cost?
* **Gateway:** `$0.045/hour` (**`~$32.85/month`**).
* **Data Processed:** **`$0.045/GB`**.
* **Static Public IPv4:** `~$3.65/month` per IP.
