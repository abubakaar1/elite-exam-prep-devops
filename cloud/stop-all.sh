#!/usr/bin/env bash
set -euo pipefail

# Optional cleanup inside the Codespace after screenshots are taken.
cd "$(dirname "$0")/.."

docker compose down || true

if kind get clusters 2>/dev/null | grep -qx "elite-exam-prep"; then
  kind delete cluster --name elite-exam-prep
fi

echo "Compose containers and kind cluster stopped."
echo "Also stop the Codespace from github.com/codespaces when you are done for the day."
