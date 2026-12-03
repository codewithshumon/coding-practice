# `jenkins-k8s.yaml` — Line-by-Line Explanation (With Real-World Production Examples)

Source file: `/home/shumon/Documents/coding-practice/practical/06-cicd-github-actions-buildkit/jenkins-k8s.yaml`

## Short Summary (TL;DR)
* **What this file does:** Deploys a **Jenkins CI controller** inside the `jenkins` Kubernetes namespace using **6 resources**: `Namespace` (`jenkins`), `ServiceAccount` (`jenkins-admin`), least-privilege `Role` (`jenkins-pod-agent` allowing `pods`, `pods/exec`, `pods/log` management), `RoleBinding`, `Deployment` (`jenkins/jenkins:lts-jdk17` on ports `8080` UI + `50000` JNLP agent, `250m`/`512Mi` requests, `1`/`1536Mi` limits, `/var/jenkins_home` on `emptyDir`), and `Service` (`ClusterIP` exposing `8080` and `50000`).
* **Why it is needed:** Runs Jenkins inside Kubernetes (instead of `docker run` on the host) and gives Jenkins RBAC permission to dynamically spin up **ephemeral Kubernetes build-agent Pods** (like rootless BuildKit Pods) on demand and delete them when builds finish.
* **Real-world production example:** In enterprise EKS/GKE clusters, Jenkins runs in its own `jenkins` namespace with a `PersistentVolumeClaim` (instead of `emptyDir`) for `/var/jenkins_home`, and uses the Kubernetes Plugin + RBAC (`jenkins-pod-agent`) to launch isolated BuildKit/Maven/Node agent Pods per CI job.

---

## Line-by-Line Breakdown

### Block 1: `Namespace` (`lines 1–4`)
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: jenkins
```
* **What it does / What the key & value mean:** `apiVersion: v1` (core K8s API) + `kind: Namespace` creates an isolated virtual folder named `jenkins`.
* **Why it is needed:** Separates CI tooling (`jenkins`) from application workloads (`dev`, `staging`, `prod`) and keeps Jenkins' RBAC permissions scoped strictly to `jenkins`.
* **Real-world production example:** Platform teams isolate CI/CD tools (`jenkins`, `argocd`, `harbor`) into dedicated namespaces so app teams cannot accidentally modify or delete CI infrastructure.

---

### Block 2: `ServiceAccount` (`lines 6–10`)
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: jenkins-admin
  namespace: jenkins
```
* **What it does / What the key & value mean:** Creates a Pod identity named `jenkins-admin` inside the `jenkins` namespace. (Notice `automountServiceAccountToken` is **not** set to `false` here—it defaults to `true`!)
* **Why it is needed:** Unlike `node-api`/`python-api`, Jenkins **must** talk to the Kubernetes API to create and delete dynamic build-agent Pods—so it needs its `ServiceAccount` token mounted.
* **Real-world production example:** Jenkins' Kubernetes Plugin reads the mounted token at `/var/run/secrets/kubernetes.io/serviceaccount/token` to authenticate with `kube-apiserver` automatically (no static kubeconfig files needed).

---

### Block 3: `Role` (`lines 12–20`)
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: jenkins-pod-agent
  namespace: jenkins
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/exec", "pods/log"]
    verbs: ["create", "delete", "get", "list", "patch", "update", "watch"]
```
* **What it does / What the key & value mean:**
  * `apiVersion: rbac.authorization.k8s.io/v1` / `kind: Role`: Namespace-scoped RBAC permission set named `jenkins-pod-agent` in `jenkins`.
  * `apiGroups: [""]`: Core Kubernetes API group.
  * `resources: ["pods", "pods/exec", "pods/log"]`: Allows managing Pods, running commands inside agent containers (`pods/exec`), and streaming build logs (`pods/log`).
  * `verbs: ["create", "delete", "get", "list", "patch", "update", "watch"]`: Full lifecycle permissions for those Pods—while **excluding** `secrets`, `deployments`, or other namespaces (`prod`).
* **Why it is needed:** Follows least-privilege RBAC—Jenkins can launch and clean up ephemeral build-agent Pods inside `jenkins`, but cannot touch `prod` workloads or read cluster-wide `Secrets`.
* **Real-world production example:** A compromised Jenkins plugin cannot `kubectl delete` your `prod` database or read `prod` TLS secrets because its `Role` is strictly scoped to `pods*` inside `jenkins`.

---

### Block 4: `RoleBinding` (`lines 22–34`)
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: jenkins-pod-agent-binding
  namespace: jenkins
subjects:
  - kind: ServiceAccount
    name: jenkins-admin
    namespace: jenkins
roleRef:
  kind: Role
  name: jenkins-pod-agent
  apiGroup: rbac.authorization.k8s.io
```
* **What it does / What the key & value mean:** Connects (`binds`) the `Role` `jenkins-pod-agent` (`roleRef`) to the `ServiceAccount` `jenkins-admin` (`subjects`) inside `jenkins`.
* **Why it is needed:** A `Role` by itself does nothing until a `RoleBinding` assigns it to a `ServiceAccount` or `User`.
* **Real-world production example:** Every Kubernetes controller (Jenkins, Cert-Manager, External-DNS) uses `ServiceAccount` + `Role`/`ClusterRole` + `RoleBinding` to get exact API permissions.

---

### Block 5: `Deployment` (`lines 36–70`)

* **Header & Replicas (`lines 36–45`):**
  * `apiVersion: apps/v1` / `kind: Deployment` / `name: jenkins` / `namespace: jenkins` / `replicas: 1`.
  * **Why `replicas: 1`?** Jenkins is stateful (stores jobs/plugins in `/var/jenkins_home`), so standard Jenkins runs as a single controller Pod (with Kubernetes self-healing if it crashes).
* **`serviceAccountName: jenkins-admin` (`line 51`):**
  * **What it does:** Attaches the `jenkins-admin` identity (with `jenkins-pod-agent` permissions) to the Jenkins Pod.
* **`image: jenkins/jenkins:lts-jdk17` (`line 54`):**
  * **What it does:** Uses the official Long-Term Support (`lts`) Jenkins image running on Java 17 (`jdk17`).
  * **Real-world production example:** Production teams pin an exact LTS tag (e.g., `2.479.1-lts-jdk17`) or build a custom golden image with plugins pre-installed via Configuration as Code (JCasC).
* **`ports:` (`lines 55–57`):**
  * **`containerPort: 8080`:** Jenkins Web UI & HTTP webhook endpoint (e.g., for GitHub webhooks).
  * **`containerPort: 50000`:** Inbound TCP port where dynamic JNLP build-agent Pods connect back to the Jenkins controller.
  * **Without `50000`:** Build-agent Pods spun up in Kubernetes cannot register with Jenkins and builds hang waiting for an agent.
* **`resources:` (`lines 58–64`):**
  * `requests: { cpu: 250m, memory: 512Mi }` (guaranteed baseline).
  * `limits: { cpu: "1", memory: 1536Mi }` (1 full CPU core, 1.5 GiB RAM—JVM apps need higher memory than Go/Node).
* **`volumeMounts:` & `volumes:` (`lines 65–70`):**
  * Mounts `jenkins-home` (`emptyDir: {}`) at `/var/jenkins_home`.
  * **Important production note:** `emptyDir: {}` keeps data only while the Pod lives (if the Pod is deleted/recreated, Jenkins config resets). In real production, replace `emptyDir: {}` with a **`PersistentVolumeClaim` (`PVC`)** backed by EBS/GCP PD so jobs, credentials, and build history survive restarts!

---

### Block 6: `Service` (`lines 72–86`)
```yaml
apiVersion: v1
kind: Service
metadata:
  name: jenkins
  namespace: jenkins
spec:
  selector:
    app: jenkins
  ports:
    - name: http
      port: 8080
      targetPort: 8080
    - name: agent
      port: 50000
      targetPort: 50000
```
* **What it does / What the key & value mean:** Creates a `ClusterIP` `Service` named `jenkins` in `jenkins`, exposing two named ports (`http: 8080` and `agent: 50000`) and routing to Pods labeled `app: jenkins`.
* **Why it is needed:**
  1. Lets you access the Jenkins UI via `kubectl port-forward svc/jenkins -n jenkins 8080:8080` (or an Ingress).
  2. Lets dynamic Kubernetes agent Pods connect to `jenkins.jenkins.svc.cluster.local:50000` using a stable DNS name instead of a changing Pod IP.
* **Real-world production example:** Multi-port Services are standard for tools with separate UI/API and agent/control ports (Jenkins `8080`/`50000`, Argo CD, Kafka).
