pipeline {
  agent {
    kubernetes {
      yaml '''
apiVersion: v1
kind: Pod
spec:
  containers:
    - name: tools
      image: alpine/helm:3.16.4
      command: ["sleep"]
      args: ["infinity"]
    - name: buildkit
      image: moby/buildkit:rootless
      securityContext:
        seccompProfile:
          type: Unconfined
      env:
        - name: BUILDKITD_FLAGS
          value: "--oci-worker-no-process-sandbox"
    - name: trivy
      image: aquasec/trivy:latest
      command: ["sleep"]
      args: ["infinity"]
'''
    }
  }

  environment {
    REGISTRY = "kind-registry:5000"
  }

  stages {
    stage('Lint & Validate') {
      steps {
        container('tools') {
          sh '''
            helm lint practical/04-helm-packaging/polyglot-api \
              -f practical/04-helm-packaging/polyglot-api/values-dev.yaml
          '''
        }
      }
    }

    stage('Build & Push with BuildKit (Rootless)') {
      steps {
        container('buildkit') {
          sh '''
            TAG="jenkins-${BUILD_NUMBER}"
            for svc in node-api python-api go-api; do
              buildctl-daemonless.sh build \
                --frontend dockerfile.v0 \
                --local context="practical/01-production-docker/${svc}" \
                --local dockerfile="practical/01-production-docker/${svc}" \
                --output "type=image,name=${REGISTRY}/${svc}:${TAG},push=true,registry.insecure=true"
            done
          '''
        }
      }
    }

    stage('Security Scan with Trivy') {
      steps {
        container('trivy') {
          sh '''
            TAG="jenkins-${BUILD_NUMBER}"
            for svc in node-api python-api go-api; do
              trivy image --insecure --severity HIGH,CRITICAL --exit-code 0 "${REGISTRY}/${svc}:${TAG}"
            done
          '''
        }
      }
    }
  }

  post {
    success {
      echo "Build & Push succeeded! Images pushed with tag jenkins-${BUILD_NUMBER}."
    }
  }
}
