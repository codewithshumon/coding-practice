# Azure Application Gateway (+ WAF)

## Short Summary (TL;DR)
* **What it is:** Azure's managed Layer-7 HTTP/HTTPS load balancer and reverse proxy with built-in **Web Application Firewall (WAF v2)** (the Azure equivalent of **AWS ALB + WAF**).
* **How it works:** Sits in a dedicated subnet (`ApplicationGatewaySubnet`), terminates TLS using certificates from **Azure Key Vault**, inspects requests with OWASP WAF rules, and routes by host/path (`/api/*`, `/ws/*`) to AKS Pods (**AGIC / Application Gateway for Containers**) or VMs.
* **Real-world production use:** Regional HTTPS edge entry point for production AKS and App Service workloads requiring OWASP WAF protection, mTLS, and URL path routing.
* **Cost:** **Standard_v2 starts at `~$180/month`** (`$0.246/hr` fixed + capacity units), and **WAF_v2 starts at `~$320+/month`** (`$0.443/hr` fixed + capacity units)—significantly pricier than AWS ALB (`~$16/mo`)!

---

## 1. What Is Azure Application Gateway?
**Azure Application Gateway** is a regional L7 load balancer supporting TLS termination, WebSockets, cookie-based session affinity, URL rewriting, and integrated OWASP ModSecurity WAF.

---

## 2. How Does It Work?
1. **Frontend IP + Listener (`443`):** Terminates HTTPS using an SSL cert pulled automatically from **Key Vault** via Managed Identity.
2. **WAF Policy (if `WAF_v2`):** Blocks SQLi, XSS, and rate-limit abuse using OWASP CRS 3.2+ rules.
3. **Routing Rules $\rightarrow$ Backend Pool:** Routes `/node/*`, `/python/*`, `/go/*` to AKS Pod IPs (via **Application Gateway for Containers** or AGIC).

---

## 3. How It Is Used in Real-World Production Apps
* **Regulated Enterprise Ingress:** Used when security teams require WAF inspection inside the VNet before traffic reaches AKS.
* **Cost-Saving Alternative:** For smaller workloads without strict regional WAF requirements, teams often use **Azure Standard Load Balancer (`~$18/mo`) + NGINX Ingress** inside AKS, or **Azure Front Door** globally.

---

## 4. What Is the Cost?
* **Standard_v2:** `~$0.246/hour` (**`~$180/month`**) + `$0.008` per Capacity Unit-hour.
* **WAF_v2:** `~$0.443/hour` (**`~$323/month`**) + `$0.0144` per Capacity Unit-hour.
* *(Tip: Application Gateway for Containers starts around `~$21/month` + associations, making it much cheaper for AKS!)*
