#!/usr/bin/env bash
set -euo pipefail

# Runs automatically when the GitHub Codespace is created/rebuilt.
# It installs only cloud-side tools inside the Codespace. Nothing is
# installed on the student's Mac.

KIND_VERSION="${KIND_VERSION:-v0.33.0}"

case "$(uname -m)" in
  x86_64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

if ! command -v kubectl >/dev/null 2>&1; then
  echo "Installing kubectl..."
  KUBECTL_VERSION="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
  curl -fsSLO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl"
  curl -fsSLO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl.sha256"
  echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check
  sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
fi

if ! command -v kind >/dev/null 2>&1; then
  echo "Installing kind ${KIND_VERSION}..."
  curl -fsSLo kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-${ARCH}"
  sudo install -o root -g root -m 0755 kind /usr/local/bin/kind
fi

# Selenium is also run in GitHub Actions. Installing it here makes the
# optional Codespaces test run possible without another setup step.
python3 -m pip install --upgrade selenium >/dev/null 2>&1 || \
  echo "Note: Selenium pip install did not complete here; GitHub Actions will still run the Selenium job."

echo "Waiting for Docker daemon inside the Codespace..."
for _ in $(seq 1 30); do
  if docker info >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

echo
echo "Cloud tools ready:"
docker --version || echo "Docker CLI found, daemon still starting. Wait a minute and run: docker ps"
docker compose version || true
kubectl version --client
kind version
python3 --version
echo
echo "Next: bash cloud/run-compose.sh"
