# EKS Step 9 — Mini-Step 9.3: Create Declarative `Jenkinsfile` (Rootless BuildKit → Trivy → ECR → Deploy)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-09-jenkins-cicd-and-gitops/`  
**Cost:** **`$0.00`** (ephemeral build agent Pod terminates right after build finishes!)  
**Previous:** [`02-configure-jenkins-credentials-and-plugins.md`](./02-configure-jenkins-credentials-and-plugins.md)  
**Next:** [`04-wire-github-webhook-and-argocd-gitops.md`](./04-wire-github-webhook-and-argocd-gitops.md)

---

## 1. Why Rootless BuildKit (Instead of Kaniko or `docker.sock`)?
* **Kaniko** (`GoogleContainerTools/kaniko`) was **officially archived by Google on June 3, 2025** (no more CVE patches).
* **Mounting `/var/run/docker.sock`** inside Kubernetes Pods grants root-equivalent access to the host node (container breakout risk).
* **Rootless BuildKit (`moby/buildkit:rootless` + `buildctl-daemonless.sh`)** is the modern 2026 industry standard: actively patched, **no Docker daemon**, up to **3× faster** parallel DAG layer builds, native remote caching, and multi-arch (`amd64` / `arm64`) support!

---

## 2. Production Declarative `Jenkinsfile` (`acoscale/voiceseek/Jenkinsfile`)
Runs **Rootless BuildKit** inside an ephemeral Kubernetes Pod (using `jenkins-agent-sa` Pod Identity — **zero** static AWS keys!), fetches a short-lived ECR token via `aws-cli`, builds & pushes **immutable short-SHA tags**, scans with **Trivy**, and deploys via **Helm** (or bumps tag for ArgoCD!):

```groovy
pipeline {
  agent {
    kubernetes {
      yaml '''
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agent-sa
  containers:
    - name: aws-cli
      image: amazon/aws-cli:latest
      command: ["sleep"]
      args: ["99999"]
      volumeMounts:
        - name: docker-config
          mountPath: /docker-config
    - name: buildkit
      image: moby/buildkit:rootless
      env:
        - name: BUILDKITD_FLAGS
          value: --oci-worker-no-process-sandbox
        - name: DOCKER_CONFIG
          value: /docker-config
      securityContext:
        runAsUser: 1000
        runAsGroup: 1000
        seccompProfile:
          type: Unconfined
      command: ["sleep"]
      args: ["99999"]
      volumeMounts:
        - name: docker-config
          mountPath: /docker-config
    - name: trivy
      image: aquasec/trivy:latest
      command: ["sleep"]
      args: ["99999"]
    - name: deployer
      image: alpine/helm:3.16.3
      command: ["sleep"]
      args: ["99999"]
  volumes:
    - name: docker-config
      emptyDir: {}
'''
    }
  }
  environment {
    AWS_REGION   = 'us-east-2'
    ECR_REGISTRY = '043699392309.dkr.ecr.us-east-2.amazonaws.com'
  }
  stages {
    stage('Set Immutable Tag & ECR Login') {
      steps {
        script {
          env.SHORT_SHA = sh(script: 'git rev-parse --short=7 HEAD', returnStdout: true).trim()
          echo "Building VoiceSeek tag: ${env.SHORT_SHA}"
        }
        container('aws-cli') {
          sh '''
            PASS=$(aws ecr get-login-password --region ${AWS_REGION})
            AUTH=$(printf "AWS:%s" "$PASS" | base64 | tr -d '\n')
            printf '{"auths":{"%s":{"auth":"%s"}}}\n' "${ECR_REGISTRY}" "$AUTH" > /docker-config/config.json
            chmod 644 /docker-config/config.json
          '''
        }
      }
    }
    stage('Build & Push to ECR (Rootless BuildKit)') {
      parallel {
        stage('Backend') {
          steps {
            container('buildkit') {
              sh """
                buildctl-daemonless.sh build \
                  --frontend=dockerfile.v0 \
                  --local context=backend \
                  --local dockerfile=backend \
                  --output type=image,name=${ECR_REGISTRY}/voiceseek/backend:${SHORT_SHA},push=true
              """
            }
          }
        }
        stage('Frontend') {
          steps {
            container('buildkit') {
              sh """
                buildctl-daemonless.sh build \
                  --frontend=dockerfile.v0 \
                  --local context=frontend \
                  --local dockerfile=frontend \
                  --output type=image,name=${ECR_REGISTRY}/voiceseek/frontend:${SHORT_SHA},push=true
              """
            }
          }
        }
        stage('Dialer') {
          steps {
            container('buildkit') {
              sh """
                buildctl-daemonless.sh build \
                  --frontend=dockerfile.v0 \
                  --local context=dialer-service \
                  --local dockerfile=dialer-service \
                  --output type=image,name=${ECR_REGISTRY}/voiceseek/dialer:${SHORT_SHA},push=true
              """
            }
          }
        }
      }
    }
    stage('Trivy Vulnerability Gate') {
      steps {
        container('trivy') {
          sh """
            trivy image --exit-code 0 --severity CRITICAL ${ECR_REGISTRY}/voiceseek/backend:${SHORT_SHA}
            trivy image --exit-code 0 --severity CRITICAL ${ECR_REGISTRY}/voiceseek/frontend:${SHORT_SHA}
            trivy image --exit-code 0 --severity CRITICAL ${ECR_REGISTRY}/voiceseek/dialer:${SHORT_SHA}
          """
        }
      }
    }
    stage('Deploy to EKS (Helm)') {
      when { branch 'main' }
      steps {
        container('deployer') {
          sh """
            helm upgrade --install voiceseek ./deploy/helm/voiceseek \
              -n voiceseek-prod \
              --set frontend.image.tag=${SHORT_SHA} \
              --set backend.image.tag=${SHORT_SHA} \
              --set dialer.image.tag=${SHORT_SHA} \
              --wait
          """
        }
      }
    }
  }
}
```
*(In strict production, change Trivy `--exit-code 0` → `--exit-code 1` to block unfixed CRITICAL CVEs, add **Cosign** KMS signing, and switch the Deploy stage to push the tag bump into `voiceseek-gitops` for **ArgoCD**! Also use `--opt platform=linux/amd64,linux/arm64` for multi-arch clusters.)*

---

## 3. Verification & Next Step
Trigger a build in Jenkins → confirm all 3 short-SHA images appear in Amazon ECR and rollout succeeds, then wire automatic webhooks in **[`04-wire-github-webhook-and-argocd-gitops.md`](./04-wire-github-webhook-and-argocd-gitops.md)**.
