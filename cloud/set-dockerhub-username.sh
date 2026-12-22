#!/usr/bin/env bash
set -euo pipefail

# Usage: bash cloud/set-dockerhub-username.sh YOUR_DOCKERHUB_USERNAME

if [ "$#" -ne 1 ]; then
  echo "Usage: bash cloud/set-dockerhub-username.sh YOUR_DOCKERHUB_USERNAME"
  exit 1
fi

USERNAME="$1"

if ! printf '%s' "$USERNAME" | grep -Eq '^[a-z0-9][a-z0-9_-]*[a-z0-9]$'; then
  echo "That does not look like a Docker Hub username: $USERNAME"
  echo "Use only your Docker Hub username, not your email and not a password/token."
  exit 1
fi

cd "$(dirname "$0")/.."

# Replace the placeholder, or an older username, only on image lines for
# this project's three images.
sed -i -E \
  "s#^([[:space:]]*image:[[:space:]]*)[^/[:space:]]+/(elite-(frontend|backend|database):latest)#\1${USERNAME}/\2#" \
  k8s/backend.yaml k8s/database.yaml k8s/frontend.yaml

echo "Kubernetes images now point to Docker Hub user: $USERNAME"
grep -H "image:" k8s/backend.yaml k8s/database.yaml k8s/frontend.yaml
