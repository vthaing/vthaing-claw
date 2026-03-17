#!/usr/bin/env bash
# Rollback to a previous image version
# Usage: ./scripts/deploy/rollback.sh <tag>
#   Lists available versions if no tag specified
set -euo pipefail

SERVER="root@142.93.68.155"
REPO="ghcr.io/vthaing/private-claw"

if [ -z "${1:-}" ]; then
  echo "=== Available images on server ==="
  ssh "${SERVER}" "docker images '${REPO}' --format 'table {{.Tag}}\t{{.CreatedAt}}\t{{.Size}}'"
  echo ""
  echo "=== Current running image ==="
  ssh "${SERVER}" "cd /opt/openclaw && grep OPENCLAW_IMAGE .env"
  echo ""
  echo "=== Config backups ==="
  ssh "${SERVER}" "ls -la /root/.openclaw/openclaw.json.bak-* 2>/dev/null || echo 'No backups found'"
  echo ""
  echo "Usage: $0 <tag>"
  echo "Example: $0 20260317-abc1234"
  exit 0
fi

TAG="$1"
IMAGE="${REPO}:${TAG}"
echo "=== Rolling back to ${IMAGE} ==="

# Deploy the old version
exec "$(dirname "$0")/deploy.sh" "${TAG}"
