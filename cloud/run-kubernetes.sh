#!/usr/bin/env bash
set -euo pipefail

# Section C in GitHub Codespaces.
# Usage: bash cloud/run-kubernetes.sh YOUR_DOCKERHUB_USERNAME
# Images must already exist on Docker Hub (GitHub Actions pushes them,
# or use cloud/push-docker-hub.sh as a fallback).

cd "$(dirname "$0")/.."

if [ "$#" -eq 1 ]; then
  bash cloud/set-dockerhub-username.sh "$1"
elif [ "$#" -ne 0 ]; then
  echo "Usage: bash cloud/run-kubernetes.sh YOUR_DOCKERHUB_USERNAME"
  exit 1
fi

if grep -R "YOUR_DOCKERHUB_USERNAME" k8s >/dev/null; then
  echo "Docker Hub username is still a placeholder in k8s/."
  echo "Run: bash cloud/run-kubernetes.sh YOUR_DOCKERHUB_USERNAME"
  exit 1
fi

if kind get clusters 2>/dev/null | grep -qx "elite-exam-prep"; then
  echo "kind cluster 'elite-exam-prep' already exists; reusing it."
  echo "If port 30080 does not open later, delete and recreate it:"
  echo "  kind delete cluster --name elite-exam-prep"
  echo "  bash cloud/run-kubernetes.sh YOUR_DOCKERHUB_USERNAME"
else
  echo "Creating Kubernetes cluster with kind (Kubernetes in Docker)..."
  kind create cluster --name elite-exam-prep --config cloud/kind-config.yaml --wait 120s
fi

kubectl config use-context kind-elite-exam-prep >/dev/null

echo "Applying Kubernetes manifests..."
kubectl apply -f k8s/

echo "Waiting for rollouts..."
kubectl rollout status deployment/database -n elite-exam-prep --timeout=180s
kubectl rollout status deployment/backend -n elite-exam-prep --timeout=180s
kubectl rollout status deployment/frontend -n elite-exam-prep --timeout=180s

echo
kubectl get pods -n elite-exam-prep -o wide
echo
kubectl get svc -n elite-exam-prep
echo

echo "Waiting until NodePort 30080 serves papers from PostgreSQL..."
for i in $(seq 1 60); do
  if curl -fsS http://localhost:30080/api/papers 2>/dev/null | grep -q "Mathematics"; then
    echo "Kubernetes application is ready at http://localhost:30080 inside the Codespace."
    break
  fi
  if [ "$i" -eq 60 ]; then
    echo "NodePort did not become ready. Diagnostics:"
    kubectl get pods -n elite-exam-prep -o wide || true
    kubectl describe pods -n elite-exam-prep || true
    exit 1
  fi
  sleep 2
done

echo
curl -fsS http://localhost:30080/api/health
echo
echo
echo "SCREENSHOTS TO TAKE NOW:"
echo "1. kubectl get pods output above (all Running)."
echo "2. kubectl get svc output above (frontend NodePort 30080)."
echo "3. In Codespaces, open the PORTS tab, open port 30080 in the browser, screenshot the app."
echo
echo "If the username change is not committed yet, run:"
echo "  git add k8s && git commit -m \"Set Docker Hub username\" && git push"
