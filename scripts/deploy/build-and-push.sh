#!/usr/bin/env bash
# Build Docker image for linux/amd64 (server arch) and push to ghcr.io
# Usage: ./scripts/deploy/build-and-push.sh [tag]
#   tag defaults to git short SHA + date, e.g. "20260317-abc1234"
set -euo pipefail

REPO="ghcr.io/vthaing/private-claw"
TAG="${1:-$(date +%Y%m%d)-$(git rev-parse --short HEAD)}"
IMAGE="${REPO}:${TAG}"
IMAGE_LATEST="${REPO}:latest"

echo "=== Building for linux/amd64 ==="
echo "Image: ${IMAGE}"
echo "Also tagging: ${IMAGE_LATEST}"
echo ""

# Ensure logged in to ghcr.io
if ! docker login ghcr.io --username vthaing < /dev/null 2>/dev/null; then
  echo "⚠️  Not logged in to ghcr.io. Run first:"
  echo "  echo \$GITHUB_TOKEN | docker login ghcr.io -u vthaing --password-stdin"
  exit 1
fi

# Build for server architecture (x86_64 = linux/amd64)
docker buildx build \
  --platform linux/amd64 \
  --tag "${IMAGE}" \
  --tag "${IMAGE_LATEST}" \
  --push \
  .

echo ""
echo "✅ Pushed: ${IMAGE}"
echo "✅ Pushed: ${IMAGE_LATEST}"
echo ""
echo "Deploy to server:"
echo "  ./scripts/deploy/deploy.sh ${TAG}"
