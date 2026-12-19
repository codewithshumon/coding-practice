# VoiceSeek AWS Production Runbook — Amazon EKS (Large / Platform-Heavy Teams)

**Category:** Amazon EKS / Kubernetes on EC2 (Large / Platform-Heavy Enterprise Architecture)  
**Region:** US East (Ohio) — `us-east-2`  
**AWS Account ID:** `043699392309`  
**Target Domain:** `https://voiceseek.shumon.site` (Route 53 + ExternalDNS + ACM + WAFv2 + ALB/Ingress)  
**Repositories:** `acoscale/voiceseek` (App Source) + `acoscale/voiceseek-gitops` (Helm/Kustomize Manifests for ArgoCD)  
**Application Stack (Kubernetes Microservices on EKS):**
* **Next.js Frontend + BFF** (`Deployment` + `Service` + `HPA` + `PDB`, port `3000`)
* **NestJS Backend API + Socket.IO** (`Deployment` + `Service` + `HPA` + `PDB` + `PreSync` Prisma Migration `Job`, port `4000`)
* **Go Power Dialer Service** (`Deployment` + `Service` + `KEDA ScaledObject` + `PDB`, port `8080`)
* **Platform & Managed Data Layer:** Amazon RDS PostgreSQL (Multi-AZ + RDS Proxy), Amazon ElastiCache Valkey/Redis (Multi-AZ Replication Group), Amazon S3, Amazon ECR
* **Execution Strategy (3 Phases):**
  1. **Phase 1 — Console + CLI (`kubectl`, `helm`):** Build every EKS + Jenkins component screen-by-screen (`Step 0` → `Step 10`).
  2. **Phase 2 — Complete Teardown (`$0.00/hr`):** Destroy every AWS resource and run the zero-leftover sweep (`Step 11.2`).
  3. **Phase 3 — Terraform IaC Rebuild:** Rebuild the entire EKS + Jenkins stack from scratch using modular Terraform (`Step 11.3`).

---

## Master EKS Production Architecture & Progress Tracker

| Step | Phase | Sub-Parts | Focus Area |
| :--- | :--- | :--- | :--- |
| **Step 1** | EKS VPC, IP/CIDR Planning, VPC CNI & Endpoints | 4 sub-parts (1.1 – 1.4) | Avoiding IP Exhaustion, Subnet Tags & PrivateLink |
| **Step 2** | EKS Control Plane, KMS Secrets, RBAC & Managed Add-ons | 4 sub-parts (2.1 – 2.4) | Cluster Hardening, Access Entries & CSI/CNI Add-ons |
| **Step 3** | Compute Layer: System Node Group + Karpenter Autoscaling | 4 sub-parts (3.1 – 3.4) | Spot/On-Demand, Graviton, Consolidation & Drift |
| **Step 4** | IAM for Pods: EKS Pod Identity & IRSA (Zero Node Creds) | 3 sub-parts (4.1 – 4.3) | Per-Microservice Least Privilege & IMDSv2 Hop Limit |
| **Step 5** | Ingress, Load Balancing, DNS, TLS & Service Mesh | 4 sub-parts (5.1 – 5.4) | AWS LBC, ExternalDNS, cert-manager, WAF & Istio/Cilium |
| **Step 6** | External Secrets Operator (ESO) & Config Management | 3 sub-parts (6.1 – 6.3) | Secrets Manager Sync, Rotation & Reloader Checksums |
| **Step 7** | Production Workloads, Helm, Kustomize & DB Migrations | 4 sub-parts (7.1 – 7.4) | SecurityContext, Probes, PreStop Draining & PDBs |
| **Step 8** | Autoscaling & Progressive Delivery (HPA, VPA, KEDA, Rollouts) | 4 sub-parts (8.1 – 8.4) | Event-Driven Scaling & Automated Canary Rollbacks |
| **Step 9** | CI/CD & GitOps (Jenkins, ECR, Trivy/Cosign & ArgoCD) | 4 sub-parts (9.1 – 9.4) | Declarative `Jenkinsfile`, Supply-Chain Security & GitOps |
| **Step 10** | Policy-as-Code, Zero-Trust NetworkPolicies & Observability | 4 sub-parts (10.1 – 10.4) | Kyverno, NetworkPolicy, Prometheus/Grafana/Loki/OTel & Falco |
| **Step 11** | Cluster Upgrades, Velero DR, Terraform & FinOps | 4 sub-parts (11.1 – 11.4) | Zero-Downtime K8s Upgrades, Backups & OpenCost |

---

## High-Level Production Architecture

```text
Users / Telephony Webhooks
   │
   ▼
Route 53 (Managed by ExternalDNS) ──► AWS WAFv2 ──► ALB (Provisioned by AWS Load Balancer Controller)
                                                       │ (ACM TLS 1.3 + Sticky /socket.io/*)
   ┌───────────────────────────────────────────────────┴──────────────────────────────────────────────────┐
   │ Amazon EKS Cluster (Control Plane: Private+Restricted Endpoint, KMS etcd Encryption, Audit Logs)     │
   │                                                                                                      │
   │  [System Node Group (On-Demand, Tainted)]        [Karpenter NodePool (Spot + On-Demand, Graviton)]   │
   │   • CoreDNS, Karpenter, AWS LBC, ExternalDNS      • voiceseek-frontend Pods (:3000)                  │
   │   • External Secrets Operator (ESO)               • voiceseek-backend Pods  (:4000)                  │
   │   • Jenkins (Controller + Ephemeral Agents)         • voiceseek-dialer Pods   (:8080, KEDA scaled)     │
   │   • ArgoCD, Argo Rollouts, Kyverno                  • PreSync Prisma Migration Job                     │
   │   • Prometheus, Grafana, Loki, Fluent Bit, OTel     • (Builds via Jenkins → ECR → ArgoCD/Helm)         │
   └───────────────────────────────────────────────────┬──────────────────────────────────────────────────┘
                                                       │ (EKS Pod Identity / IRSA + NetworkPolicies)
                     ┌─────────────────────────────────┼─────────────────────────────────┐
                     ▼                                 ▼                                 ▼
               RDS Proxy ──► RDS PostgreSQL      ElastiCache Valkey/Redis          Amazon S3 / ECR
               (Multi-AZ + Read Replica)         (Multi-AZ Replication Group)      (PrivateLink Endpoints)
```

> **Why Large / Platform-Heavy Teams Choose EKS:**
> * **Standardized Internal Developer Platform (IDP):** Teams run dozens/hundreds of polyglot microservices (Go, Node, Python, Rust) using unified Helm charts, GitOps (ArgoCD), and policy guardrails (Kyverno).
> * **Bin-Packing & Compute Elasticity:** Karpenter provisions exact right-sized EC2 Spot/Graviton nodes in ~45 seconds and consolidates underutilized nodes automatically.
> * **Rich CNCF Ecosystem:** Native support for KEDA event scaling, Argo Rollouts canary releases, Service Mesh mTLS, and OpenTelemetry observability.

---

## Step 1: EKS VPC, IP/CIDR Planning, VPC CNI & Endpoints
**Goal:** Prevent the #1 real-world EKS outage (**VPC IP address exhaustion**) and isolate cluster traffic over private AWS endpoints.

* **Sub-part 1.1 — Large CIDR Sizing (Why EKS Needs More IPs Than EC2/ECS):**
  * With **AWS VPC CNI**, every Pod receives a real IPv4 address from your VPC subnet (plus warm pre-allocated IPs on ENIs). Small `/24` subnets run out of IPs immediately.
  * **VPC Primary CIDR:** `10.0.0.0/16` (65,536 IPs) across 3 AZs (`us-east-2a`, `us-east-2b`, `us-east-2c`):
    * **Public Subnets (`/24` — small, only ALB & NAT GWs):** `10.0.0.0/24`, `10.0.1.0/24`, `10.0.2.0/24`
    * **Private Node/Pod Subnets (`/19` — 8,190 IPs per AZ!):** `10.0.32.0/19`, `10.0.64.0/19`, `10.0.96.0/19`
    * **Isolated Data Subnets (`/22` — RDS, RDS Proxy, ElastiCache):** `10.0.128.0/22`, `10.0.132.0/22`, `10.0.136.0/22`
  * **Secondary VPC CIDR (`100.64.0.0/16` — CG-NAT space) + Custom Networking (Enterprise Pattern):**
    * When corporate networks limit RFC1918 (`10.x`) IPs, attach a non-routable `100.64.0.0/16` secondary CIDR solely for Pods (`ENIConfig`), while Nodes stay in `10.0.x.x`.
* **Sub-part 1.2 — Mandatory Subnet Tags (AWS LBC & Karpenter Won't Work Without These):**
  * **Public Subnets:** `kubernetes.io/role/elb = 1`, `kubernetes.io/cluster/voiceseek-prod-eks = shared`
  * **Private Node Subnets:** `kubernetes.io/role/internal-elb = 1`, `karpenter.sh/discovery = voiceseek-prod-eks`
* **Sub-part 1.3 — VPC CNI Prefix Delegation & Warm IP Tuning:**
  * Normally, a `t3.medium` only allows 3 ENIs × 6 IPs = 17 Pods max. Enable **Prefix Delegation** (`ENABLE_PREFIX_DELEGATION=true`) on the `vpc-cni` add-on so AWS assigns `/28` (16 IPs) prefixes per slot, boosting Pod density to **110+ Pods per node** even on small instances.
* **Sub-part 1.4 — Multi-AZ NAT Gateways & PrivateLink VPC Endpoints:**
  * Deploy **1 NAT Gateway per AZ** (3 total) for AZ resilience.
  * Deploy **S3 Gateway Endpoint** (free) + **Interface Endpoints** (`ecr.api`, `ecr.dkr`, `sts`, `logs`, `ec2`, `secretsmanager`, `ssm`, `eks-auth`) so image pulls, pod IAM token exchanges, and logs bypass NAT data fees (`$0.045/GB`).

---

## Step 2: EKS Control Plane, KMS Secrets, RBAC & Managed Add-ons
**Goal:** Deploy a hardened EKS control plane with encrypted `etcd` Secrets, full audit logging, modern Access Entries (no legacy `aws-auth` ConfigMap hacks), and essential managed add-ons.

* **Sub-part 2.1 — EKS Control Plane Configuration (Kubernetes `1.31`):**
  * **Endpoint Access:**
    * `endpoint_private_access = true` (nodes & internal CI runners talk to API server privately).
    * `endpoint_public_access = true` with `public_access_cidrs` restricted to corporate VPN / GitHub runner IPs (or `false` entirely in strict enterprises using self-hosted GitHub runners inside the VPC).
  * **Control Plane Logging (All 5 log types enabled → CloudWatch):**
    * `api`, `audit`, `authenticator`, `controllerManager`, `scheduler` (critical for investigating `kubectl` actions, auth failures, and scheduler issues).
  * **Envelope Encryption for Kubernetes Secrets:**
    * Configure `encryption_config` with a Customer-Managed KMS Key (`alias/voiceseek-eks-secrets-kms`) so Kubernetes `Secret` objects are encrypted in `etcd` with KMS envelope encryption.
* **Sub-part 2.2 — EKS Access Entries & Kubernetes RBAC (Replaces Legacy `aws-auth`):**
  * Use EKS `authentication_mode = "API"` (or `API_AND_CONFIG_MAP` during migration).
  * Create **EKS Access Entries** mapped to IAM Roles:
    * `PlatformAdminRole` → `AmazonEKSClusterAdminPolicy` (Cluster scope)
    * `DeveloperReadOnlyRole` → `AmazonEKSViewPolicy` (Namespace `voiceseek-prod` only — devs can inspect pods/logs without mutating prod!)
    * `GitHubActionsCIRole` / `ArgoCDRole` → scoped `RoleBinding` for deployments.
* **Sub-part 2.3 — Core EKS Managed Add-ons:**
  * **`vpc-cni`** (`ENABLE_PREFIX_DELEGATION=true`, `ENABLE_NETWORK_POLICY=true` for built-in eBPF NetworkPolicy enforcement, or replaced completely by **Cilium** in eBPF mode).
  * **`coredns`** (scaled to `>= 2` replicas across AZs + PodDisruptionBudget; optionally tuned with **NodeLocal DNSCache** at high QPS to prevent `conntrack` UDP timeouts!).
  * **`kube-proxy`** (or replaced by Cilium `kube-proxy`-free eBPF routing).
  * **`aws-ebs-csi-driver`** (mandatory since Kubernetes 1.23+ removed in-tree EBS driver; required for Prometheus/Grafana/Loki PVCs). Create default encrypted `gp3` `StorageClass`:
    ```yaml
    apiVersion: storage.k8s.io/v1
    kind: StorageClass
    metadata:
      name: gp3-encrypted
      annotations:
        storageclass.kubernetes.io/is-default-class: "true"
    provisioner: ebs.csi.aws.com
    volumeBindingMode: WaitForFirstConsumer
    allowVolumeExpansion: true
    parameters:
      type: gp3
      encrypted: "true"
      kmsKeyId: "arn:aws:kms:us-east-2:043699392309:key/<KMS_KEY_ID>"
    ```
  * **`eks-pod-identity-agent`** (DaemonSet enabling EKS Pod Identity on every node).
  * **`aws-efs-csi-driver`** (optional, only if any workload requires `ReadWriteMany` shared POSIX storage across Pods).
* **Sub-part 2.4 — Managed Data Tier (External to EKS):**
  * **Rule of Thumb in Real Production:** Never run production PostgreSQL or critical stateful databases inside EKS unless you have a dedicated DBA/Operator team (e.g., CloudNativePG). Keep **RDS PostgreSQL (Multi-AZ) + RDS Proxy + ElastiCache Valkey/Redis (Multi-AZ) + S3** managed outside EKS in the Isolated Data Subnets, allowing inbound `5432`/`6379` **only** from the EKS Node Security Group.

---

## Step 3: Compute Layer — System Node Group + Karpenter Autoscaling
**Goal:** Separate critical cluster control add-ons onto a stable On-Demand node group while letting **Karpenter** dynamically provision right-sized, consolidated Spot & Graviton nodes for VoiceSeek workloads.

* **Sub-part 3.1 — System Managed Node Group (Critical Add-ons Only):**
  * **Config:** `2 × m6i.large` (or `t3.medium` / `m7g.large`) On-Demand across 2–3 AZs, IMDSv2 enforced (`http_put_response_hop_limit = 1`), encrypted `gp3` EBS.
  * **Taint:** `CriticalAddonsOnly=true:NoSchedule`
  * **Runs:** CoreDNS, Karpenter controller, AWS Load Balancer Controller, ExternalDNS, ArgoCD, Prometheus/Grafana, Kyverno.
  * *Why?* Application traffic spikes or Spot interruptions can never starve or crash CoreDNS/Karpenter!
* **Sub-part 3.2 — Karpenter Setup (Replaces Legacy Cluster Autoscaler):**
  * Install Karpenter via Helm into `kube-system` or `karpenter` namespace with:
    * IAM Role (`KarpenterControllerRole`) to launch/terminate EC2s + read Spot pricing.
    * **SQS Interruption Queue + EventBridge Rules** so Karpenter receives AWS Spot 2-minute interruption notices, EC2 rebalance recommendations, and scheduled maintenance events, cordoning/draining nodes cleanly before termination!
* **Sub-part 3.3 — Karpenter `EC2NodeClass` & `NodePool` (`karpenter/voiceseek-nodepool.yaml`):**
  ```yaml
  apiVersion: karpenter.k8s.aws/v1
  kind: EC2NodeClass
  metadata:
    name: voiceseek-al2023
  spec:
    amiSelectorTerms:
      - alias: al2023@latest
    role: "KarpenterNodeRole-voiceseek-prod-eks"
    subnetSelectorTerms:
      - tags:
          karpenter.sh/discovery: "voiceseek-prod-eks"
    securityGroupSelectorTerms:
      - tags:
          karpenter.sh/discovery: "voiceseek-prod-eks"
    metadataOptions:
      httpEndpoint: enabled
      httpProtocolIPv6: disabled
      httpPutResponseHopLimit: 1   # Blocks Pods from calling EC2 IMDSv2 node role!
      httpTokens: required
    blockDeviceMappings:
      - deviceName: /dev/xvda
        ebs:
          volumeSize: 40Gi
          volumeType: gp3
          encrypted: true
          deleteOnTermination: true
  ---
  apiVersion: karpenter.sh/v1
  kind: NodePool
  metadata:
    name: voiceseek-compute
  spec:
    template:
      spec:
        nodeClassRef:
          group: karpenter.k8s.aws
          kind: EC2NodeClass
          name: voiceseek-al2023
        expireAfter: 720h # Rotate nodes every 30 days automatically for fresh AMI security patches
        requirements:
          - key: kubernetes.io/arch
            operator: In
            values: ["arm64", "amd64"]
          - key: karpenter.sh/capacity-type
            operator: In
            values: ["spot", "on-demand"]
          - key: karpenter.k8s.aws/instance-category
            operator: In
            values: ["c", "m", "r"]
          - key: karpenter.k8s.aws/instance-generation
            operator: Gt
            values: ["5"]
    limits:
      cpu: "100"
      memory: 256Gi
    disruption:
      consolidationPolicy: WhenEmptyOrUnderutilized
      consolidateAfter: 60s
      budgets:
        - nodes: "10%" # Never disrupt more than 10% of nodes simultaneously
  ```
* **Sub-part 3.4 — Dedicated On-Demand Fallback / Stateful NodePool:**
  * For workloads that must never run on Spot (e.g., long-lived WebSocket gateway or Prometheus), create a second `NodePool` with `capacity-type: ["on-demand"]` and taint `workload=stateless-od:NoSchedule` (or use `topologySpreadConstraints` + Pod weights).

---

## Step 4: IAM for Pods — EKS Pod Identity & IRSA (Zero Node Credentials)
**Goal:** Grant AWS API permissions (`S3`, `Secrets Manager`, `SQS`, `SES`) strictly per Kubernetes `ServiceAccount`, never to the underlying EC2 node role.

* **Sub-part 4.1 — Block Node Role Leakage (`HopLimit = 1`):**
  * Because `EC2NodeClass` enforces `httpPutResponseHopLimit: 1`, any Pod trying to query `http://169.254.169.254` fails (the container veth→host bridge consumes 1 hop).
* **Sub-part 4.2 — Modern Standard: EKS Pod Identity (`eks-pod-identity-agent`):**
  * Unlike IRSA, EKS Pod Identity requires **no OIDC provider URL per cluster** and lets you reuse one IAM role cleanly across clusters via `aws_eks_pod_identity_association`:
    * `voiceseek-prod` / `voiceseek-dialer-sa` → `voiceseek-dialer-pod-role` (allows `s3:PutObject` on `voiceseek-prod-media/recordings/*` only).
    * `voiceseek-prod` / `voiceseek-backend-sa` → `voiceseek-backend-pod-role` (allows `s3:GetObject`/`PutObject` on exports & recordings).
    * `voiceseek-prod` / `voiceseek-frontend-sa` → **NO IAM role attached** (zero AWS privileges!).
* **Sub-part 4.3 — Legacy/Widely Used Standard: IRSA (IAM Roles for Service Accounts via OIDC):**
  * Still heavily tested in interviews and used in older clusters:
    1. Associate EKS cluster's OIDC issuer URL with AWS IAM (`iam:CreateOpenIDConnectProvider`).
    2. IAM Role trust policy checks `sts:AssumeRoleWithWebIdentity` matching `system:serviceaccount:voiceseek-prod:voiceseek-backend-sa`.
    3. Annotate Kubernetes `ServiceAccount`:
       ```yaml
       apiVersion: v1
       kind: ServiceAccount
       metadata:
         name: voiceseek-backend-sa
         namespace: voiceseek-prod
         annotations:
           eks.amazonaws.com/role-arn: arn:aws:iam::043699392309:role/voiceseek-backend-irsa
       ```

---

## Step 5: Ingress, Load Balancing, DNS, TLS & Service Mesh
**Goal:** Expose VoiceSeek cleanly over HTTPS with automated DNS, automated TLS, WAF protection, and optionally mTLS between pods.

* **Sub-part 5.1 — Pattern 1 (AWS-Native): AWS Load Balancer Controller (LBC) → ALB (`IP` Mode):**
  * LBC watches `Ingress` resources and registers **Pod IPs directly** as ALB targets (`target-type: ip`, bypassing `NodePort` extra hops!).
  * Multiple `Ingress` objects share **one ALB** via `alb.ingress.kubernetes.io/group.name: voiceseek-prod` (saves ~$20/mo per Ingress!).
  * **Production Ingress (`k8s/ingress.yaml`):**
    ```yaml
    apiVersion: networking.k8s.io/v1
    kind: Ingress
    metadata:
      name: voiceseek-ingress
      namespace: voiceseek-prod
      annotations:
        alb.ingress.kubernetes.io/group.name: voiceseek-prod
        alb.ingress.kubernetes.io/scheme: internet-facing
        alb.ingress.kubernetes.io/target-type: ip
        alb.ingress.kubernetes.io/listen-ports: '[{"HTTP": 80}, {"HTTPS": 443}]'
        alb.ingress.kubernetes.io/ssl-redirect: "443"
        alb.ingress.kubernetes.io/ssl-policy: ELBSecurityPolicy-TLS13-1-2-2021-06
        alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:us-east-2:043699392309:certificate/<ACM_CERT_ID>
        alb.ingress.kubernetes.io/wafv2-acl-arn: arn:aws:wafv2:us-east-2:043699392309:regional/webacl/voiceseek-waf/<ID>
        alb.ingress.kubernetes.io/load-balancer-attributes: deletion_protection.enabled=true,access_logs.s3.enabled=true,access_logs.s3.bucket=voiceseek-alb-logs
        alb.ingress.kubernetes.io/target-group-attributes: deregistration_delay.timeout_seconds=30,stickiness.enabled=true,stickiness.lb_cookie.duration_seconds=86400
    spec:
      ingressClassName: alb
      rules:
        - host: voiceseek.shumon.site
          http:
            paths:
              - path: /api/v1
                pathType: Prefix
                backend:
                  service:
                    name: voiceseek-backend-svc
                    port: { number: 4000 }
              - path: /webhooks
                pathType: Prefix
                backend:
                  service:
                    name: voiceseek-backend-svc
                    port: { number: 4000 }
              - path: /socket.io
                pathType: Prefix
                backend:
                  service:
                    name: voiceseek-backend-svc
                    port: { number: 4000 }
              - path: /
                pathType: Prefix
                backend:
                  service:
                    name: voiceseek-frontend-svc
                    port: { number: 3000 }
    ```
* **Sub-part 5.2 — Pattern 2 (Platform-Heavy): NLB → Ingress-NGINX / Envoy Gateway (Gateway API):**
  * Many large teams prefer **1 AWS NLB** (with Proxy Protocol v2) forwarding L4 traffic into an in-cluster **Ingress-NGINX** or **Kubernetes Gateway API (Envoy Gateway / Cilium)** deployment because:
    * Keeps complex routing, regex rewrites, rate-limiting, mTLS client-cert auth, and canary weights portable across clouds.
    * Uses **`cert-manager`** inside the cluster to automatically issue & renew Let's Encrypt TLS certificates (`ClusterIssuer` via Route 53 DNS-01 challenge).
* **Sub-part 5.3 — ExternalDNS (Automated Route 53 Sync):**
  * Runs in `kube-system` with Pod Identity scoped to your Route 53 Hosted Zone (`shumon.site`).
  * Automatically creates/updates the `A (Alias)` + `TXT` ownership records for `voiceseek.shumon.site` whenever an `Ingress` or `Gateway` changes.
* **Sub-part 5.4 — Service Mesh (Istio / Cilium / Linkerd — Enterprise Tier):**
  * Used when compliance (SOC2/HIPAA/PCI) or scale demands:
    * Automatic **zero-trust mTLS** between `frontend → backend → dialer` pods with rotating SPIFFE identities.
    * Fine-grained L7 retries, circuit breaking, fault injection, and golden-signal service topology maps (Kiali / Hubble).

---

## Step 6: External Secrets Operator (ESO) & Configuration Management
**Goal:** Keep AWS Secrets Manager as the single source of truth and never commit base64 Kubernetes `Secret` YAML into Git.

* **Sub-part 6.1 — Install External Secrets Operator (ESO):**
  * Deploy ESO via Helm (`external-secrets` namespace) using EKS Pod Identity / IRSA (`voiceseek-eso-role`) with read-only access to `secretsmanager:GetSecretValue` on `voiceseek/prod/*` and `ssm:GetParameter*` on `/voiceseek/prod/*`.
* **Sub-part 6.2 — `ClusterSecretStore` & `ExternalSecret` (`k8s/external-secret.yaml`):**
  ```yaml
  apiVersion: external-secrets.io/v1beta1
  kind: SecretStore
  metadata:
    name: aws-secrets-manager
    namespace: voiceseek-prod
  spec:
    provider:
      aws:
        service: SecretsManager
        region: us-east-2
  ---
  apiVersion: external-secrets.io/v1beta1
  kind: ExternalSecret
  metadata:
    name: voiceseek-backend-secrets
    namespace: voiceseek-prod
  spec:
    refreshInterval: 1h
    secretStoreRef:
      name: aws-secrets-manager
      kind: SecretStore
    target:
      name: voiceseek-backend-secrets
      creationPolicy: Owner
    dataFrom:
      - extract:
          key: voiceseek/prod/backend
  ```
* **Sub-part 6.3 — Automatic Pod Rollout on Secret/Config Change (`Stakater Reloader`):**
  * Kubernetes does **not** restart Pods automatically when a `Secret` or `ConfigMap` updates.
  * Install **Stakater Reloader** (or Helm `checksum/config` annotations) and add `reloader.stakater.com/auto: "true"` to Deployments so rotated Secrets Manager values trigger an automatic rolling restart.

---

## Step 7: Production Workloads, Helm, Kustomize & DB Migrations
**Goal:** Author hardened, zero-downtime Kubernetes manifests packaged cleanly for multi-environment promotion (`dev` → `staging` → `prod`).

* **Sub-part 7.1 — Production `Deployment` Spec (`voiceseek-backend`):**
  ```yaml
  apiVersion: apps/v1
  kind: Deployment
  metadata:
    name: voiceseek-backend
    namespace: voiceseek-prod
    annotations:
      reloader.stakater.com/auto: "true"
  spec:
    replicas: 3
    revisionHistoryLimit: 5
    strategy:
      type: RollingUpdate
      rollingUpdate:
        maxUnavailable: 0
        maxSurge: 1
    selector:
      matchLabels: { app: voiceseek-backend }
    template:
      metadata:
        labels: { app: voiceseek-backend }
      spec:
        serviceAccountName: voiceseek-backend-sa
        terminationGracePeriodSeconds: 45
        topologySpreadConstraints:
          - maxSkew: 1
            topologyKey: topology.kubernetes.io/zone
            whenUnsatisfiable: DoNotSchedule
            labelSelector:
              matchLabels: { app: voiceseek-backend }
        securityContext:
          runAsNonRoot: true
          runAsUser: 1001
          fsGroup: 1001
          seccompProfile:
            type: RuntimeDefault
        containers:
          - name: backend
            image: 043699392309.dkr.ecr.us-east-2.amazonaws.com/voiceseek-nestjs:<GIT_SHA>
            ports:
              - containerPort: 4000
                name: http
            envFrom:
              - configMapRef: { name: voiceseek-backend-config }
              - secretRef: { name: voiceseek-backend-secrets }
            resources:
              requests:
                cpu: 250m
                memory: 512Mi
              limits:
                memory: 1Gi   # Real-world best practice: set memory limit = no CPU limit throttling (or tuned CPU limit)
            securityContext:
              allowPrivilegeEscalation: false
              readOnlyRootFilesystem: true
              capabilities:
                drop: ["ALL"]
            volumeMounts:
              - name: tmp
                mountPath: /tmp
            lifecycle:
              preStop:
                exec:
                  # Wait for kube-proxy / AWS LBC endpoints to remove this pod BEFORE closing listener
                  command: ["/bin/sh", "-c", "sleep 5"]
            startupProbe:
              httpGet: { path: /health, port: http }
              failureThreshold: 30
              periodSeconds: 2
            readinessProbe:
              httpGet: { path: /health, port: http }
              periodSeconds: 5
              failureThreshold: 3
            livenessProbe:
              httpGet: { path: /health, port: http }
              periodSeconds: 15
              failureThreshold: 3
        volumes:
          - name: tmp
            emptyDir: {}
  ```
* **Sub-part 7.2 — `PodDisruptionBudget` (`PDB` — Required for Karpenter & EKS Upgrades):**
  ```yaml
  apiVersion: policy/v1
  kind: PodDisruptionBudget
  metadata:
    name: voiceseek-backend-pdb
    namespace: voiceseek-prod
  spec:
    minAvailable: 2   # Or maxUnavailable: 1 (Never set minAvailable == replicas, or node drains deadlock!)
    selector:
      matchLabels: { app: voiceseek-backend }
  ```
* **Sub-part 7.3 — Helm Chart + Kustomize Structure (`voiceseek-gitops` Repo):**
  * Platform teams create one reusable Helm chart (`charts/microservice/`) or per-service chart + **Kustomize overlays**:
    ```text
    voiceseek-gitops/
    ├── apps/                         # ArgoCD Application / ApplicationSet definitions
    ├── charts/voiceseek-service/     # Reusable Chart (Deployment, Service, HPA, PDB, ExternalSecret, Ingress)
    └── environments/
        ├── staging/values-backend.yaml
        └── prod/
            ├── values-frontend.yaml
            ├── values-backend.yaml
            └── values-dialer.yaml
    ```
* **Sub-part 7.4 — Prisma Database Migrations via ArgoCD `PreSync` / Helm Hook `Job`:**
  * Never run migrations inside `Deployment` entrypoint! Use a Kubernetes `Job` annotated with `argocd.argoproj.io/hook: PreSync` and `argocd.argoproj.io/hook-delete-policy: BeforeHookCreation`.
  * ArgoCD runs the migration `Job` to completion **before** upgrading `voiceseek-backend` Pods; if the migration fails, the deployment aborts automatically.

---

## Step 8: Autoscaling & Progressive Delivery (HPA, VPA, KEDA, Argo Rollouts)
**Goal:** Scale pods automatically on real load/queues, right-size resource requests, and release safely with automated canary rollbacks.

* **Sub-part 8.1 — Metrics Server + HPA (`HorizontalPodAutoscaler` `autoscaling/v2`):**
  * Install `metrics-server` (for CPU/memory metrics).
  * Configure HPA for `voiceseek-backend` (`minReplicas: 3`, `maxReplicas: 20`, target CPU `65%`, stabilization window `300s` on scale-down to prevent flapping).
* **Sub-part 8.2 — KEDA (`Kubernetes Event-driven Autoscaling`) for Go Dialer & Workers:**
  * Scale `voiceseek-dialer` (or async call workers) based on **Redis list length**, **SQS queue depth**, or **Prometheus query** (e.g., active call jobs):
    ```yaml
    apiVersion: keda.sh/v1alpha1
    kind: ScaledObject
    metadata:
      name: voiceseek-dialer-scaler
      namespace: voiceseek-prod
    spec:
      scaleTargetRef:
        name: voiceseek-dialer
      minReplicaCount: 2
      maxReplicaCount: 30
      triggers:
        - type: prometheus
          metadata:
            serverAddress: http://kube-prometheus-stack-prometheus.monitoring:9090
            metricName: voiceseek_active_dial_queue
            threshold: "50"
            query: sum(voiceseek_dialer_queue_depth)
    ```
* **Sub-part 8.3 — VPA (`VerticalPodAutoscaler` in `Off` Mode):**
  * Run VPA with `updateMode: "Off"` (or with **Goldilocks**) so platform engineers get data-driven recommendations for `resources.requests` and `limits`, preventing OOMKills and wasted CPU.
* **Sub-part 8.4 — Progressive Delivery with Argo Rollouts (Canary + Blue/Green):**
  * Replace standard `Deployment` with `Rollout` for critical services:
    1. Shift **10%** of traffic to canary Pod → run `AnalysisTemplate` querying Prometheus (`http_5xx_rate < 1%` and `p95_latency < 400ms` for 5 minutes).
    2. If healthy → promote to **25% → 50% → 100%**.
    3. If 5xx spikes → **automatic instant rollback** to stable ReplicaSet!

---

## Step 9: CI/CD & GitOps (Jenkins Pipeline, ECR, Trivy/Cosign & ArgoCD)
**Goal:** Use **Jenkins** for CI (building, scanning, signing & pushing container images to Amazon ECR) and decouple CD via **Helm / ArgoCD** GitOps sync — achieving full auditability, ephemeral build agents, and zero long-lived static AWS keys.

* **Sub-part 9.1 — Jenkins Hosting & Zero-Static-Key Auth:**
  * **Option A (Real Production Pattern — Inside EKS):** Install Jenkins Controller via Helm (`jenkins/jenkins`) in the `jenkins` namespace with an EBS `gp3` PVC, **Jenkins Kubernetes Plugin** (spins up ephemeral ARM64 build agent Pods only during builds and destroys them immediately afterward!), and **EKS Pod Identity / IRSA** for passwordless `ecr:*` pushes (zero static `AKIA` keys!).
  * **Option B (Dedicated EC2 / Local Docker for Low-Cost Lab):** Run Jenkins in Docker locally (`docker compose`) or on a small EC2 host with IAM Instance Profile + GitHub Webhook (or `ngrok`/Cloudflare Tunnel for local webhooks).
* **Sub-part 9.2 — Hardened Declarative `Jenkinsfile` (`acoscale/voiceseek/Jenkinsfile`):**
  1. **Checkout & Code Quality:** GitHub Webhook triggers Multibranch Pipeline (`main` / PRs); run ESLint, TypeScript check, `go test -race ./...`.
  2. **Container Build (`Rootless BuildKit` — Daemonless inside K8s!):** Build `linux/amd64` (or multi-arch `amd64,arm64`) images from `frontend/Dockerfile`, `backend/Dockerfile`, and `dialer-service/Dockerfile` via `moby/buildkit:rootless` without mounting risky host `/var/run/docker.sock`! *(Replaces legacy Kaniko, archived by Google on June 3, 2025.)*
  3. **Container Vulnerability Scan (`Trivy`):** Fail build on unfixed `CRITICAL` CVEs before pushing to ECR.
  4. **Push to Amazon ECR (Immutable Tags):** Enable **Image Tag Mutability = IMMUTABLE**, **ECR Scan on Push**, and Lifecycle Policy (keep last 30 tagged images). Tag every image with short Git SHA (`${env.GIT_COMMIT.take(7)}`, never `:latest`!).
  5. **Image Signing (`Sigstore Cosign`):** Sign the ECR digest (via KMS key alias in AWS KMS — zero plaintext signing key!).
  6. **Deploy Stage (Choose Direct Helm OR GitOps):**
     * **Direct CD (Fast Lab):** `helm upgrade --install voiceseek ... --set image.tag=${SHORT_SHA}` + `kubectl rollout status`.
     * **GitOps CD (Enterprise Prod):** Jenkins updates the image tag in `acoscale/voiceseek-gitops/environments/prod/values-*.yaml` and pushes (or opens a PR) for **ArgoCD** to sync!
* **Sub-part 9.3 — ArgoCD GitOps Engine (Pull-Based CD):**
  * Installed in `argocd` namespace with SSO (GitHub/Okta OIDC) and RBAC.
  * **App-of-Apps / `ApplicationSet`:** Watches `acoscale/voiceseek-gitops` and reconciles Helm/Kustomize manifests into `voiceseek-prod`.
  * **Self-Heal & Prune:** Any manual `kubectl edit` drift in production is automatically reverted by ArgoCD within 3 minutes.
  * **SyncWaves:** Ensure `Namespace` / `ExternalSecret` (`wave -2`) → `Service` (`wave -1`) → `PreSync Migration Job` → `Deployment` (`wave 0`) → `Ingress` (`wave 1`).
* **Sub-part 9.4 — Alternative Lightweight GitOps Tool:**
  * **FluxCD v2** (lightweight alternative to ArgoCD with native Image Automation Controller).

---

## Step 10: Policy-as-Code, Zero-Trust NetworkPolicies & Full Observability
**Goal:** Enforce security compliance automatically at Kubernetes admission time, isolate pod-to-pod networking, and run full MELT observability (Metrics, Events, Logs, Traces).

* **Sub-part 10.1 — Admission Policy-as-Code (`Kyverno` or `OPA Gatekeeper`):**
  * Enforce `ClusterPolicy` rules (Audit mode first → Enforce mode):
    * **Block `:latest` image tags** and require images only from `043699392309.dkr.ecr.us-east-2.amazonaws.com/*`.
    * **Verify Cosign image signature** before allowing any Pod to start in `voiceseek-prod`!
    * **Require `runAsNonRoot: true`**, drop `ALL` capabilities, disallow `privileged: true` / `hostNetwork: true`.
    * **Require `resources.requests` and `limits`** and standard labels (`app`, `owner`, `env`).
* **Sub-part 10.2 — Zero-Trust Pod Networking (`NetworkPolicy` via Cilium or AWS VPC CNI):**
  * Apply a **Default-Deny All Ingress & Egress** `NetworkPolicy` in `voiceseek-prod`, then explicitly allow:
    * DNS (`UDP/TCP 53`) to `kube-system` (`coredns`).
    * ALB CIDR → `voiceseek-frontend:3000` & `voiceseek-backend:4000`.
    * `voiceseek-frontend` → `voiceseek-backend:4000` → `voiceseek-dialer:8080`.
    * `voiceseek-backend` & `voiceseek-dialer` → RDS (`5432`), Redis (`6379`), HTTPS (`443` external APIs).
    * **Result:** `voiceseek-frontend` is blocked at the kernel eBPF layer from ever opening a socket to PostgreSQL, Redis, or the Go Dialer!
* **Sub-part 10.3 — Full Observability Stack (Metrics, Logs & Traces):**
  * **Metrics (`kube-prometheus-stack` or AWS Managed Prometheus + Grafana):**
    * Prometheus scrapes Pod `/metrics` (`prom-client` in NestJS, `prometheus/client_golang` in Go), `kube-state-metrics`, `node-exporter`, and `cAdvisor`.
    * **Alertmanager** routes SLO burn-rate alerts (e.g., error budget burn, `KubePodCrashLooping`, `KubeNodeNotReady`, `PersistentVolumeFillingUp`) to PagerDuty/Slack.
  * **Logs (`Fluent Bit` DaemonSet → `Grafana Loki` or CloudWatch Container Insights):**
    * Streams `/var/log/containers/*.log` (JSON stdout) with Kubernetes metadata (`namespace`, `pod`, `container`, `node`) to Loki (backed by S3!) or CloudWatch.
  * **Distributed Tracing (`OpenTelemetry Collector` → `Grafana Tempo` / AWS X-Ray):**
    * Sidecar or DaemonSet OTel Collector receives OTLP traces + injects Kubernetes attributes so every request is traced end-to-end across Next.js → NestJS → Go Dialer → Postgres.
* **Sub-part 10.4 — Runtime Threat Detection (`Falco` / `GuardDuty EKS Runtime Monitoring`):**
  * eBPF kernel sensor detects unexpected runtime behaviors inside Pods in real time: spawning a shell (`/bin/sh`), reading `/etc/shadow`, outbound crypto-mining connections, or modifying binaries in a container.

---

## Step 11: Cluster Upgrades, Velero DR, Terraform & FinOps
**Goal:** Keep the cluster safely upgraded without downtime, back up cluster state for disaster recovery, manage everything via Terraform, and control Kubernetes spend.

* **Sub-part 11.1 — Zero-Downtime EKS Upgrade Runbook:**
  1. Scan manifests for deprecated Kubernetes APIs using **`pluto`** or **`kubent`** before upgrading!
  2. Read AWS EKS release notes & verify add-on compatibility (`vpc-cni`, `coredns`, `aws-ebs-csi-driver`, `karpenter`, `aws-load-balancer-controller`).
  3. Upgrade **Staging EKS** first (1 minor version at a time, e.g., `1.30 → 1.31`), validate via smoke tests.
  4. Upgrade **Production Control Plane** → upgrade Managed Add-ons → roll System Node Group → let **Karpenter Drift** replace worker nodes smoothly respecting every `PodDisruptionBudget`.
* **Sub-part 11.2 — Cluster Backup & Disaster Recovery (`Velero`):**
  * Deploy **Velero** scheduled daily to back up Kubernetes resources (`Deployments`, `Ingresses`, `ConfigMaps`, CRDs) and CSI EBS volume snapshots (e.g., Prometheus/Grafana state) into an encrypted cross-region S3 bucket.
  * Because all app manifests live in `voiceseek-gitops` and databases live in RDS + S3, a full cluster rebuild from Terraform + ArgoCD takes **< 30 minutes**.
* **Sub-part 11.3 — Production Terraform Layout (`terraform-aws-modules`):**
  ```text
  eks-infra/
  ├── 01-network/          # terraform-aws-modules/vpc/aws (3 AZs, /19 private subnets, Endpoints, Tags)
  ├── 02-data/             # RDS Multi-AZ, RDS Proxy, ElastiCache, S3, KMS, Secrets Manager
  ├── 03-eks-cluster/      # terraform-aws-modules/eks/aws (Control plane, Access Entries, System NG, Add-ons)
  ├── 04-eks-addons/       # Karpenter, AWS LBC, ExternalDNS, ESO, Jenkins, ArgoCD, Prometheus (Helm)
  └── 05-gitops-bootstrap/ # Root ArgoCD App-of-Apps pointing to acoscale/voiceseek-gitops
  ```
* **Sub-part 11.4 — Kubernetes FinOps & Cost Optimization:**
  * **OpenCost / Kubecost:** Attribute exact dollar cost per namespace, team, and microservice (`voiceseek-dialer` vs `voiceseek-backend` vs `monitoring`).
  * **Biggest Cost Levers on EKS:**
    * **Karpenter Spot + Graviton (`arm64`) + Consolidation:** Typically saves **45–65%** compared to static x86 On-Demand node groups.
    * **Right-size Pod `requests` via VPA/Goldilocks:** Over-requested CPU/RAM is the #1 source of cloud waste in Kubernetes.
    * **VPC Endpoints (`ecr`, `s3`, `logs`)** + **Single Shared ALB** (`group.name`) + **Loki on S3** (far cheaper than CloudWatch Logs or Elasticsearch/OpenSearch at high log volume).
  * **Estimated Real-World Monthly Cost Baseline (`us-east-2`):**
    * **Control Plane:** `$73/mo` (`$0.10/hr` per EKS cluster; note: Extended Support versions cost `$0.60/hr` = `~$438/mo` — always stay on Standard Support!).
    * **Compute (System NG + Karpenter Nodes):** `~$150–$400+/mo` depending on traffic/observability footprint.
    * **Networking + Data (3 NAT GWs, Endpoints, ALB, RDS Multi-AZ, ElastiCache):** `~$220–$350+/mo`.
    * **Typical Enterprise Production Total:** **`~$450 – $1,000+/month`**.
