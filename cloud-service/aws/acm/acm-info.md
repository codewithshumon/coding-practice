# AWS ACM (AWS Certificate Manager)

## Short Summary (TL;DR)
* **What it is:** AWS's managed SSL/TLS certificate service that issues, validates, and **automatically renews** public (and private) TLS certificates for your domains.
* **How it works:** You request a cert for `*.example.com` / `api.example.com`, validate ownership via a Route 53 DNS `CNAME` record, and attach the ACM ARN to **CloudFront**, **ALB**, or **API Gateway**—ACM renews it automatically before expiry with zero downtime.
* **Real-world production use:** Eliminates manual `openssl` cert generation and expired-cert outages across all production HTTPS endpoints (`api.example.com`, `app.example.com`, `argocd.internal`).
* **Cost:** **Public SSL/TLS certificates used with AWS services (ALB, CloudFront, API Gateway) are `$0.00` (100% Free)!** *(Only Private CAs for internal PKI cost `$400/month`.)*

---

## 1. What Is ACM?
**AWS Certificate Manager (ACM)** handles the full lifecycle of X.509 SSL/TLS certificates. Note that **public ACM certificates cannot be exported** as `.key`/`.crt` files to put inside a Pod—they attach directly to managed AWS edge services (ALB, NLB, CloudFront, API Gateway).

---

## 2. How Does It Work?
1. **Request:** Request a cert for `api.example.com` and `*.example.com` (wildcard) via Terraform or Console.
2. **DNS Validation (Recommended):** ACM gives you a DNS `CNAME` record; Route 53 adds it automatically in seconds.
3. **Attach & Auto-Renew:** You reference the ACM Certificate ARN on your CloudFront distribution or ALB Listener (`443`). ~60 days before expiration, ACM automatically renews and rotates the certificate with **zero downtime** as long as the DNS CNAME remains in Route 53.

---

## 3. How It Is Used in Real-World Production Apps
* **CloudFront:** Requires ACM certificates to be created in **`us-east-1`** (North Virginia), regardless of where your S3/EKS lives.
* **EKS + ALB Ingress:** Annotate Kubernetes `Ingress` with `alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:...` and the AWS Load Balancer Controller attaches it to the ALB automatically.
* **Production Best Practices:**
  * Always use **DNS Validation** (auto-renews hands-free), never Email Validation.
  * Keep ACM certs in **`us-east-1`** for CloudFront, and in your **workload region** for regional ALBs.

---

## 4. What Is the Cost?
* **Public SSL/TLS Certificates (attached to ALB, NLB, CloudFront, API Gateway):** **`$0.00` (100% Free)**.
* **AWS Private Certificate Authority (Private CA for internal mTLS):** `$400/month` per CA + `$0.75` per certificate issued (most K8s teams use free `cert-manager` internally instead).
