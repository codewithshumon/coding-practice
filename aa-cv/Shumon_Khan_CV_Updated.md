# Shumon Khan

**Senior Software Engineer | DevOps Engineer**

Dhaka, Bangladesh · +880 1312 114141 · [dev.shumonkhan@gmail.com](mailto:dev.shumonkhan@gmail.com)  
[shumon.scaledive.com](https://shumon.scaledive.com) · [linkedin.com/in/shumondotdev](https://linkedin.com/in/shumondotdev) · [github.com/codewithshumon](https://github.com/codewithshumon)

Senior software and DevOps engineer with **over 4 years** of experience building and running production systems across ERP, SaaS, e-commerce and corporate platforms (**10+ applications delivered**). Owns the full lifecycle, from system design to **AWS**, **Terraform** IaC, Kubernetes GitOps delivery and client handover. Cut Docker build time by **35%** and memory use by **40%**; sustained **99.9%** uptime across production systems.

---

## Experience

### Unisoft Systems Limited · Dhaka, Bangladesh
*Dec 2024 – Present*

**Senior Software Engineer**
- Architected and delivered **6** production systems (ERP, POS, SaaS, e-commerce) serving **20,000+** users, leading design from requirements to client handover. Built REST APIs and backend services with NestJS, FastAPI, Django and Spring Boot.
- Run GitOps CI/CD on Docker, Kubernetes and Argo CD, cutting deploy time from 45 min to 8 min and sustaining **99.9%** uptime.
- Set up monitoring and logging with Prometheus, Grafana and Loki/ELK, reducing incident resolution time by **40%**.
- Integrated AI-assisted workflows (Claude Code) that shortened feature delivery by **30%**.

**Software Engineer** *(Dec 2024 – Apr 2025)*
- Delivered features across Next.js/React frontends and NestJS, Express backends; promoted to Senior within **6 months**.

### QRBD Limited · Dhaka, Bangladesh
*Oct 2022 – Nov 2024*

**Full Stack Developer**
- Built Next.js and React interfaces for e-commerce, invoicing, POS, analytics and settings; collaborated with designers and backend engineers on UI and REST API integration.
- Replaced Ant Design with a custom merchant-store UI, preserving visual fidelity while reducing Docker build time by **35%** and memory usage by **40%**.
- Built WebSocket chat and notifications, plus multi-page PDF invoices, quotations and vouchers.

---

## Selected Projects

### VoiceSeek — Multi-Architecture AWS Cloud Platform *(Fargate · EC2 · EKS)*
Deployed a 3-service app (Go dialer, NestJS API/Socket.IO, Next.js) on a hardened 3-tier Multi-AZ VPC (PrivateLink endpoints, Flow Logs, NACLs, chained SGs, WAFv2, ACM TLS 1.3, **Route 53**). Built **ECS Fargate + ECR + GitHub Actions**; zero-SSH **EC2 Graviton + ASG** with **Packer** Golden AMIs, `systemd`/Nginx/`tmpfs` RAM secrets, **SSM**, **CodePipeline/CodeBuild (ARM64)** and **Terraform** IaC (S3 state locking, `for_each`); and **EKS** with **Karpenter**, Pod Identity, AWS LBC, ESO, **Helm** and **Jenkins** (BuildKit, Trivy, Cosign) + Argo CD GitOps.  
**Stack:** AWS (VPC, Route 53, EKS, ECS Fargate, EC2/ASG, ALB, WAFv2, KMS, RDS, ElastiCache/Valkey, S3, SSM, CodePipeline), Terraform, Packer, Helm, Jenkins, Karpenter, Argo CD, systemd, Nginx

### Smart Academy — Education management ([mysmart.academy](https://mysmart.academy))
Built the website, admin dashboard and student, teacher and parent portals with Moodle LMS and Gibbon SMS. Added Socket.IO chat, email/SMS/push alerts, and bKash, Nagad and SSLCommerz payments. Serves **2,000+** students.  
**Stack:** Next.js, NestJS, PostgreSQL, Moodle LMS, Gibbon SMS, Socket.IO, bKash, Nagad, SSLCommerz

### Bazrin — E-commerce & POS ([bazrin.com](https://bazrin.com))
Developed the customer website, merchant store and super-admin portal with POS, invoicing and analytics. Added WebSocket chat and automated PDFs for invoices, sales, quotations and vouchers using Puppeteer. Used by **300+** merchants.  
**Stack:** Next.js, Express.js, Java (Spring Boot), PostgreSQL, WebSocket, Puppeteer

### Smart Hi-Tech Industries Ltd — Corporate website ([smart-hitech.com](https://smart-hitech.com))
Built a dynamic corporate website, product catalog and admin CMS for Bangladesh’s HONOR smartphone manufacturing partner so non-technical staff manage content independently.  
**Stack:** Next.js, Node.js, MongoDB

---

## Technical Skills

| Category | Skills |
| --- | --- |
| **Languages** | JavaScript, TypeScript, Go, Python, Java, Bash |
| **Frontend** | React, Next.js, Redux, Zustand, Tailwind CSS |
| **Backend** | NestJS, Express.js, Fastify, Go (Echo, Gin), FastAPI, Django, Spring Boot, REST APIs, GraphQL, gRPC, WebSocket, Socket.IO |
| **Data & Messaging** | MySQL, PostgreSQL, MongoDB, Redis/Valkey, RabbitMQ, Kafka, Prisma, TypeORM, GORM |
| **Architecture** | Microservices, System Design, Zero-Trust Networking, IMDSv2, Agile / Scrum, JWT, OAuth, SSL/TLS, Secrets Management |
| **Testing** | Jest, Cypress, Playwright, Unit & Integration Testing |
| **Cloud & DevOps** | Docker, Kubernetes (Karpenter, HPA/PDB), Helm, Argo CD, Terraform (S3 remote state, locking), Packer, Ansible, Prometheus, Grafana, Loki, ELK, CloudWatch, Linux (`systemd`), Nginx |
| **Cloud Services** | AWS (VPC, Route 53, EC2, ASG, ALB, ECS Fargate, EKS, ECR, RDS, ElastiCache/Valkey, S3, IAM, KMS, WAFv2, ACM, Secrets Manager, SSM, CodePipeline, CodeBuild, Budgets/SNS, CloudFront), Azure (AKS, Blob Storage, Azure DevOps), Google Cloud (GKE, Cloud Run, Cloud Storage) |
| **CI/CD & Tools** | GitOps, IaC, GitHub Actions, GitLab CI, Jenkins (BuildKit), External Secrets Operator, Kyverno, Trivy, Cosign, Git, Claude Code, Kilo Code, Figma |

---

## Open Source

- **popup-menu** — Customizable React popup menu with animation and automatic positioning.
- **number-to-words** — Number-to-words conversion with currency support.

---

## Education & Certifications

**BBS**  
National University · *2021*

English — Fluent · Bangla — Native

---

More work: [npmjs.com/~codeshumon](https://npmjs.com/~codeshumon) · [youtube.com/@DeCodeShumon](https://youtube.com/@DeCodeShumon)
