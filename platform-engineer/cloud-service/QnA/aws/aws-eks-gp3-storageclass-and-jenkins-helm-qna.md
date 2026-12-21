# Amazon EKS `gp3` StorageClass & Jenkins Controller (Helm Install) Q&A

**Services:** Amazon EKS (`v1.37`), Amazon EBS CSI Driver, AWS KMS (`voiceseek-eks-kms`), Kubernetes `StorageClass` / `PVC`, Jenkins (Helm `v3`), Kubernetes Plugin & RBAC  
**Topic:** Line-by-Line Breakdown of Creating a KMS-Encrypted Default `gp3` StorageClass (`WaitForFirstConsumer`, `allowVolumeExpansion`), Unsetting Legacy `gp2`, Installing Jenkins Controller via Helm (Every `--set` Flag, Plugins, `ClusterIP` Security, Sizing, `rbac.create`), and Verifying `sc`, `pvc`, and `pods`

---

## Q1: Why do we create a custom `gp3` `StorageClass` first — and what does every single line of it mean?

### Short Summary

Out of the box, EKS ships only with legacy **`gp2`** (slower, 20% pricier, unencrypted by default). Creating a **`gp3` `StorageClass`** gives Jenkins (and later Prometheus/Grafana/Loki) **faster, cheaper, KMS-encrypted EBS disks**, and **`WaitForFirstConsumer`** guarantees every disk is created in the **same Availability Zone** as the Pod using it!

---

### Detailed Explanation

#### Line-by-Line Breakdown

| Line | Exact Meaning | Why It Matters |
|---|---|---|
| **`apiVersion: storage.k8s.io/v1`** | Uses Kubernetes' stable Storage API. | Standard across all modern EKS clusters. |
| **`kind: StorageClass`** | Blueprint telling Kubernetes *how* to dynamically create EBS disks when a Pod asks for a `PersistentVolumeClaim` (`PVC`). | No manual EBS volume creation in the AWS Console! |
| **`metadata.name: gp3`** | Name referenced by `persistence.storageClass=gp3`. | Matches industry convention (`gp2` → `gp3`). |
| **`storageclass.kubernetes.io/is-default-class: "true"`** | Marks `gp3` as the cluster default for any PVC that omits `storageClassName`. | Ensures future tools (Prometheus, Loki) automatically get encrypted `gp3` disks. |
| **`provisioner: ebs.csi.aws.com`** | Routes volume requests to our **Amazon EBS CSI Driver** add-on (using `voiceseek-ebs-csi-pod-role`!). | Without the EBS CSI driver + Pod Identity, PVCs stay `Pending` forever! |
| **`volumeBindingMode: WaitForFirstConsumer`** | **Delays creating the EBS disk until Kubernetes chooses a node/AZ for the Pod.** | EBS disks are **locked to one AZ** — without this, Kubernetes might create the disk in `2a` while the Pod lands in `2b`, causing `Multi-Attach / Volume node affinity conflict`! |
| **`allowVolumeExpansion: true`** | Lets you grow a disk later (e.g., `10Gi → 50Gi`) just by editing the PVC YAML. | Zero data loss or recreation when Jenkins jobs grow! |
| **`parameters.type: gp3`** | Requests AWS **`gp3`** SSD (3,000 IOPS baseline free, ~20% cheaper than `gp2`). | Better performance per dollar on every volume size. |
| **`parameters.encrypted: "true"`** | Encrypts every EBS disk at rest. | Mandatory security baseline in production / SOC2 / HIPAA. |
| **`parameters.kmsKeyId: arn:...5a41acce-...`** | Uses our Customer Managed KMS Key (`voiceseek-eks-kms`). | Consistent end-to-end CMK encryption across EKS, ECR, RDS, Valkey, S3, and EBS. |

#### What Does `kubectl patch storageclass gp2 ...` Do?

* Turns off the `"default"` flag on legacy **`gp2`** so Kubernetes never has **two** competing default StorageClasses.
* `2>/dev/null || true` safely ignores the error if `gp2` doesn't exist in your cluster version.

### Common Gotchas & Interview Takeaways

* **Interview gold:** *"Always set `volumeBindingMode: WaitForFirstConsumer` on EBS StorageClasses in multi-AZ EKS clusters — otherwise PVCs can provision in the wrong AZ and leave Pods stuck `Pending`!"*
* **Remember teardown:** EBS volumes created by PVCs stick around and bill `$0.08/GB-mo` if you delete the cluster without deleting PVCs first!

---

## Q2: What does every single line and `--set` flag of `helm upgrade --install jenkins jenkins/jenkins ...` do?

### Short Summary

It deploys the **Jenkins Controller** inside its own **`jenkins`** namespace, attaches a persistent **`10Gi` encrypted `gp3` volume** (so jobs, plugins, and history survive Pod restarts!), pre-installs the **5 core plugins** needed for Kubernetes-native CI/CD, and keeps Jenkins **private** (`ClusterIP`) behind Kubernetes until we wire our HTTPS ALB Ingress.

---

### Detailed Explanation

#### Line-by-Line Breakdown Table

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`kubectl create namespace jenkins --dry-run=client -o yaml \| kubectl apply -f -`** | Idempotently creates the `jenkins` namespace. | Isolates CI/CD tooling from production app Pods (`voiceseek-prod`). |
| **`helm repo add jenkins https://charts.jenkins.io`** + **`update`** | Registers Jenkins' official Helm chart catalog and refreshes index. | Pulls latest Jenkins LTS chart compatible with K8s `1.37`. |
| **`helm upgrade --install jenkins jenkins/jenkins -n jenkins`** | Idempotently installs/upgrades release `jenkins` into namespace `jenkins`. | Safe to re-run when changing plugins or config later! |
| **`--set controller.serviceType=ClusterIP`** | Exposes Jenkins **only internally** inside the VPC (no `$16+/mo` public ELB!). | Access privately via `kubectl port-forward` or our **shared ALB** (`https://jenkins.shumon.site`) with ACM TLS! |
| **`--set controller.resources.requests.cpu=250m`** | Guarantees 0.25 vCPU for scheduling. | Keeps Jenkins fitting neatly on our `2 × c7i-flex.large` nodes without triggering extra EC2 launches! |
| **`--set controller.resources.requests.memory=512Mi`** | Guarantees 512 MiB RAM baseline. | Java/Jenkins won't starve small nodes at startup. |
| **`--set controller.resources.limits.memory=1536Mi`** | Hard RAM ceiling (`1.5 GiB`). | Stops a runaway JVM heap from crashing sibling Pods (CoreDNS, Karpenter, ESO) on the same node! |
| **`installPlugins[0]=kubernetes`** | Installs the **Kubernetes Plugin**. | Lets Jenkins spawn **ephemeral build agent Pods** (running Rootless BuildKit!) on demand and delete them after each build! |
| **`installPlugins[1]=workflow-aggregator`** | Installs the **Pipeline** suite (`Jenkinsfile`). | Enables declarative `pipeline { ... }` builds stored in Git. |
| **`installPlugins[2]=git`** | Installs Git checkout support. | Clones `acoscale/voiceseek` inside build agents. |
| **`installPlugins[3]=github`** | Installs GitHub integration & webhooks. | Triggers builds automatically on `git push main`. |
| **`installPlugins[4]=pipeline-stage-view`** | Adds visual stage progress bars in Jenkins UI. | Easy debugging of Build / Trivy / Deploy timing & failures. |
| **`--set persistence.size=10Gi`** | Requests a `10 GiB` EBS volume for `/var/jenkins_home`. | Preserves jobs, credentials, build history, and plugins across Pod restarts/upgrades (`~$0.80/mo` prorated). |
| **`--set persistence.storageClass=gp3`** | Uses our encrypted **`gp3` StorageClass** created in Step 1. | Fast SSD + KMS CMK encryption + same-AZ binding! |
| **`--set serviceAccount.name=jenkins-controller-sa`** | Separate Kubernetes identity for the **Jenkins Controller**. | **Least privilege:** the **controller** only spawns agent Pods (`rbac.create=true`); only ephemeral **build agents** use `jenkins-agent-sa` (Pod Identity → ECR push)! |
| **`--set rbac.create=true`** | Creates Kubernetes `Role` + `RoleBinding` for Jenkins Controller. | Grants Jenkins permission to create/watch/delete ephemeral agent Pods inside namespace `jenkins`. |
| **`--wait --timeout 10m`** | Waits up to 10 min for Jenkins to finish downloading plugins & become healthy. | First boot downloads plugins + initializes JVM (~2–4 min); default 5 min timeout can be tight. |

#### Least-Privilege Separation: Controller SA vs. Agent SA

```text
jenkins-controller-sa  ──► K8s RBAC ONLY (spawn/delete agent Pods in 'jenkins' ns — ZERO AWS IAM!)
jenkins-agent-sa       ──► EKS Pod Identity (voiceseek-jenkins-agent-role — ECR push ONLY to voiceseek/*!)
```

### Common Gotchas & Interview Takeaways

* **Never run builds on the Jenkins Controller itself:** Use **ephemeral Kubernetes agent Pods** (via the `kubernetes` plugin) so every build runs clean, isolated, and scales to `0` idle build servers!
* **Why `2/2 Running`?** The official Jenkins Helm chart runs **2 containers** in the controller Pod: `jenkins` (main JVM) + `config-reload` (auto-reloads JCasC config/plugins).

---

## Q3: What does `kubectl get sc,pvc,pods -n jenkins` verify?

### Short Summary

It checks all **3 layers** at once in a single command: **`StorageClass` (`gp3`)** exists as default, **`PVC` (`jenkins`)** is **`Bound`** to a real KMS-encrypted EBS volume in AWS, and the **`jenkins-0` Pod** is **`2/2 Running`**!

---

### Detailed Explanation

| Resource | Healthy Output | What If Something's Stuck? |
|---|---|---|
| **`sc` (`gp3`)** | `gp3 (default)` with provisioner `ebs.csi.aws.com` | If missing, `pvc` stays `Pending`. |
| **`pvc` (`jenkins`)** | `STATUS = Bound`, `CAPACITY = 10Gi`, `STORAGECLASS = gp3` | Run `kubectl describe pvc jenkins -n jenkins` to check EBS CSI / AZ errors. |
| **`pods` (`jenkins-0`)** | `READY = 2/2`, `STATUS = Running` | Run `kubectl logs jenkins-0 -n jenkins -c init` if stuck downloading plugins. |

### Common Gotchas & Interview Takeaways

* **Checking the real disk in AWS Console:** Open **EC2 → Elastic Block Store → Volumes** — you'll see a real `10 GiB gp3` **encrypted** volume attached to one of your `c7i-flex.large` nodes with tag `kubernetes.io/created-for/pvc/name: jenkins`!
