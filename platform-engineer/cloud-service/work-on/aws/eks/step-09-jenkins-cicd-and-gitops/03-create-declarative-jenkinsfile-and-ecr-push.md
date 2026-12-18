# EKS Step 9 — Mini-Step 9.3: Create Declarative `Jenkinsfile` (Kaniko → Trivy → ECR → Deploy)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-09-jenkins-cicd-and-gitops/`  
**Cost:** **`$0.00`** (ephemeral build agent Pod terminates right after build finishes!)  
**Previous:** [`02-configure-jenkins-credentials-and-plugins.md`](./02-configure-jenkins-credentials-and-plugins.md)  
**Next:** [`04-wire-github-webhook-and-argocd-gitops.md`](./04-wire-github-webhook-and-argocd-gitops.md)

---

## 1. Production Declarative `Jenkinsfile` (`acoscale/voiceseek/Jenkinsfile`)
Runs **daemonless Kaniko** inside an ephemeral Kubernetes Pod (no dangerous `/var/run/docker.sock` mount!), scans with **Trivy**, pushes **immutable short-SHA tags** to Amazon ECR, and deploys via **Helm** (or bumps tag for ArgoCD!):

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
    - name: kaniko
      image: gcr.io/kaniko-project/executor:debug
      command: ["sleep"]
      args: ["99999"]
    - name: trivy
      image: aquasec/trivy:latest
      command: ["sleep"]
      args: ["99999"]
    - name: deployer
      image: alpine/helm:3.16.3
      command: ["sleep"]
      args: ["99999"]
'''
    }
  }
  environment {
    AWS_REGION  = 'us-east-2'
    ECR_REGISTRY = '043699392309.dkr.ecr.us-east-2.amazonaws.com'
  }
  stages {
    stage('Set Immutable Tag') {
      steps {
        script {
          env.SHORT_SHA = sh(script: 'git rev-parse --short=7 HEAD', returnStdout: true).trim()
          echo "Building VoiceSeek tag: ${env.SHORT_SHA}"
        }
      }
    }
    stage('Build & Push to ECR (Parallel)') {
      parallel {
        stage('Backend') {
          steps {
            container('kaniko') {
              sh """
                /kaniko/executor \
                  --context=backend \
                  --dockerfile=backend/Dockerfile \
                  --destination=${ECR_REGISTRY}/voiceseek/backend:${SHORT_SHA}
              """
            }
          }
        }
        stage('Frontend') {
          steps {
            container('kaniko') {
              sh """
                /kaniko/executor \
                  --context=frontend \
                  --dockerfile=frontend/Dockerfile \
                  --destination=${ECR_REGISTRY}/voiceseek/frontend:${SHORT_SHA}
              """
            }
          }
        }
        stage('Dialer') {
          steps {
            container('kaniko') {
              sh """
                /kaniko/executor \
                  --context=dialer-service \
                  --dockerfile=dialer-service/Dockerfile \
                  --destination=${ECR_REGISTRY}/voiceseek/dialer:${SHORT_SHA}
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
*(In strict production, change Trivy `--exit-code 0` → `--exit-code 1` to block unfixed CRITICAL CVEs, add **Cosign** KMS signing, and switch the Deploy stage to push the tag bump into `voiceseek-gitops` for **ArgoCD**!)*

---

## 2. Verification & Next Step
Trigger a build in Jenkins → confirm all 3 short-SHA images appear in Amazon ECR and rollout succeeds, then wire automatic webhooks in **[`04-wire-github-webhook-and-argocd-gitops.md`](./04-wire-github-webhook-and-argocd-gitops.md)**.
