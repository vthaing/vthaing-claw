#!/usr/bin/env bash
# Deploy a specific image version to the server
# Usage: ./scripts/deploy/deploy.sh [tag]
#   tag defaults to "latest"
set -euo pipefail

SERVER="root@142.93.68.155"
REPO="ghcr.io/vthaing/private-claw"
TAG="${1:-latest}"
IMAGE="${REPO}:${TAG}"

echo "=== Deploying ${IMAGE} to server ==="

# Backup current config before deploy
ssh "${SERVER}" "cp /root/.openclaw/openclaw.json /root/.openclaw/openclaw.json.bak-\$(date +%Y%m%d-%H%M%S) 2>/dev/null || true"

# Update .env with new image
ssh "${SERVER}" "cd /opt/openclaw && sed -i 's|^OPENCLAW_IMAGE=.*|OPENCLAW_IMAGE=${IMAGE}|' .env && echo 'Updated .env to ${IMAGE}'"

# Pull new image
ssh "${SERVER}" "docker pull ${IMAGE}"

# Restart gateway
ssh "${SERVER}" "cd /opt/openclaw && docker compose up -d openclaw-gateway"

# Wait for health
echo "Waiting for gateway to be healthy..."
sleep 15
if ssh "${SERVER}" "curl -fsS http://127.0.0.1:18789/healthz"; then
  echo ""
  echo "✅ Deploy successful: ${IMAGE}"
else
  echo ""
  echo "⚠️  Gateway not healthy. Check logs:"
  echo "  ssh ${SERVER} 'cd /opt/openclaw && docker compose logs openclaw-gateway --tail 20'"
fi
