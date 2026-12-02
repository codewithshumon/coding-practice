# Step 6b: Jenkins in Kubernetes (`kind`) + Rootless BuildKit

This runs **Jenkins inside `kind`** with **dynamic Kubernetes Agent Pods** (the real-world enterprise pattern on EKS/AKS/GKE)—using **rootless BuildKit** (no Docker daemon!) and **Trivy** inside Pods.

---

## 1. Deploy Jenkins into `kind`
```bash
cd /home/shumon/Documents/coding-practice/practical/06-cicd-github-actions-buildkit
kubectl apply -f jenkins-k8s.yaml

# Wait for Jenkins Pod to be Ready (~2 min first pull)
kubectl wait --for=condition=ready pod -l app=jenkins -n jenkins --timeout=300s
```

---

## 2. Get Initial Admin Password & Open Jenkins UI
```bash
kubectl exec -n jenkins deploy/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword
kubectl port-forward svc/jenkins -n jenkins 8082:8080
```
Open **`http://localhost:8082`** in your browser -> Paste the password -> **Install suggested plugins**.

---

## 3. Configure Kubernetes Cloud Agent (One-Time Setup)
1. In Jenkins UI: **Manage Jenkins -> Plugins -> Available plugins** -> Install **`Kubernetes`** plugin.
2. **Manage Jenkins -> Clouds -> New cloud** -> Name: `kind`, Type: **Kubernetes**.
3. Click **Kubernetes Cloud details**:
   - **Jenkins URL:** `http://jenkins.jenkins.svc.cluster.local:8080`
   - **Jenkins tunnel:** `jenkins.jenkins.svc.cluster.local:50000`
   - Save.

---

## 4. Create & Run Your Pipeline Job
1. **New Item** -> Name: `polyglot-cicd` -> Type: **Pipeline** -> OK.
2. Under **Pipeline**:
   - **Definition:** `Pipeline script from SCM`
   - **SCM:** `Git`
   - **Repository URL:** `https://github.com/codewithshumon/coding-practice.git`
   - **Branch:** `*/main`
   - **Script Path:** `Jenkinsfile`
3. Click **Save** -> **Build Now**.
4. Watch `kubectl get pods -n jenkins -w`—Jenkins will spin up a temporary agent Pod with `helm` + `buildkit:rootless` + `trivy`, build & push to `kind-registry:5000`, scan, and delete the Pod automatically!
