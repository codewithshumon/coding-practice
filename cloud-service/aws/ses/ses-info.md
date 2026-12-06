# Amazon SES (Simple Email Service)

## Short Summary (TL;DR)
* **What it is:** AWS's scalable, pay-as-you-go **transactional & marketing email sending service** (the AWS equivalent of SendGrid, Postmark, or Mailgun).
* **How it works:** You verify your domain in Route 53 using **DKIM, SPF, and DMARC** DNS records, request **Production Access** (to leave the initial Sandbox), and send emails from your apps via AWS SDK (`sesv2`) or SMTP credentials.
* **Real-world production use:** Sends OTPs, password-reset links, signup confirmations, invoices, and order receipts from `node-api` / `python-api` / `go-api` with high deliverability and bounce/complaint tracking via SNS.
* **Cost:** **`$0.10` per 1,000 emails sent** (`10,000` emails = `$1.00`!), plus `$0.12/GB` for attachments—far cheaper than most third-party email SaaS plans.

---

## 1. What Is SES?
**Amazon Simple Email Service (SES)** handles reliable email delivery, IP reputation, DKIM signing, and bounce/complaint handling so your application servers never run their own Postfix/SMTP daemons (which almost always land in spam).

---

## 2. How Does It Work?
1. **Domain Verification:** SES gives you 3 `CNAME` records for **DKIM** + SPF/DMARC records; Route 53 adds them automatically.
2. **Sandbox $\rightarrow$ Production:** New AWS accounts start in **SES Sandbox** (can only email verified addresses, max 200/day). You open a quick AWS support ticket explaining your use case + bounce handling to unlock production sending.
3. **Bounce & Complaint Handling:** SES publishes bounces/complaints to an **SNS Topic** $\rightarrow$ SQS/Lambda so your app automatically suppresses invalid emails (protecting your sender reputation!).

---

## 3. How It Is Used in Real-World Production Apps
* **Async Email Worker:** `node-api` pushes an `EmailRequested` message to **SQS** $\rightarrow$ worker Pod calls **SES** `SendEmail` (using IAM IRSA—no SMTP password needed!).
* **Production Best Practices:**
  * Never send emails synchronously inside an HTTP request—always queue via SQS.
  * Configure **Configuration Sets** + **SNS bounce/complaint suppression** to keep bounce rate `< 5%` (otherwise AWS can pause your SES account).

---

## 4. What Is the Cost?
* **Outbound Emails:** **`$0.10` per 1,000 emails** (`$10` for 100,000 emails!).
* **Attachments:** `$0.12/GB` of attachment data.
* **Dedicated IP (optional, only for high-volume senders):** `$24.95/month` per IP (or **Managed Dedicated IPs** starting at `$15/mo`).
* **Free Tier:** 3,000 message charges/month free for the first 12 months.
