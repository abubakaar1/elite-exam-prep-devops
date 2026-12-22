#!/usr/bin/env bash
set -euo pipefail

# Fallback only: GitHub Actions normally builds and pushes the images.
# Usage: bash cloud/push-docker-hub.sh YOUR_DOCKERHUB_USERNAME
# When Docker asks for a password, paste a Docker Hub access token
# with Read & Write permission. Do not put the token in code or chat.

if [ "$#" -ne 1 ]; then
  echo "Usage: bash cloud/push-docker-hub.sh YOUR_DOCKERHUB_USERNAME"
  exit 1
fi

USERNAME="$1"
cd "$(dirname "$0")/.."

bash cloud/set-dockerhub-username.sh "$USERNAME"

echo "Logging in to Docker Hub as $USERNAME..."
docker login -u "$USERNAME"

docker build -t "$USERNAME/elite-frontend:latest" ./frontend
docker build -t "$USERNAME/elite-backend:latest" ./backend
docker build -t "$USERNAME/elite-database:latest" ./database

docker push "$USERNAME/elite-frontend:latest"
docker push "$USERNAME/elite-backend:latest"
docker push "$USERNAME/elite-database:latest"

echo
echo "Pushed:"
echo "  $USERNAME/elite-frontend:latest"
echo "  $USERNAME/elite-backend:latest"
echo "  $USERNAME/elite-database:latest"
echo "Screenshot your Docker Hub repositories page showing all 3 images."
