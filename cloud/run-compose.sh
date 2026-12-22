#!/usr/bin/env bash
set -euo pipefail

# Section A in GitHub Codespaces: build and run all 3 tiers with Compose.
cd "$(dirname "$0")/.."

echo "Building and starting frontend + backend + PostgreSQL..."
docker compose up --build -d

echo "Waiting until the frontend can load papers from backend + PostgreSQL..."
for i in $(seq 1 60); do
  if curl -fsS http://localhost:8080/api/papers 2>/dev/null | grep -q "Mathematics"; then
    echo "Application is ready."
    break
  fi
  if [ "$i" -eq 60 ]; then
    echo "Application did not become ready. Recent logs:"
    docker compose logs --tail=100
    exit 1
  fi
  sleep 2
done

echo
docker compose ps
echo
docker ps
echo
echo "Health check:"
curl -fsS http://localhost:8080/api/health
echo
echo
echo "SCREENSHOTS TO TAKE NOW:"
echo "1. This terminal showing docker ps with elite-frontend, elite-backend, elite-database."
echo "2. In Codespaces, open the PORTS tab, open port 8080 in the browser, screenshot the app."
echo "Demo login: student@elite.edu / exam123"
echo
echo "When finished with Compose screenshots, run: docker compose down"
