#!/usr/bin/env bash
# Build the OpenCode + OpenChamber image OUTSIDE Coolify and publish it, so the production host only
# pulls it. A source build of this monorepo adds ~13 GB to the builder's disk; running it on the
# Coolify host (bme-hills-02) repeatedly filled that 150 GB disk and took coolify-db down with it.
#
# Run on bme-trade-02 (460 GB, plenty of headroom). Requires write:packages on the GitHub token.
#
#   ./build-and-push.sh            # build, push :<git-sha> and :latest
#   ./build-and-push.sh --no-push  # build only
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "$0")" && pwd)
IMAGE=ghcr.io/bluemogul1914/bm-opencode
SHA=$(git -C "$REPO_ROOT" rev-parse --short HEAD)
OWNER=bluemogul1914

echo "[build] $IMAGE:$SHA from $REPO_ROOT/opencode-source"
docker build -t "$IMAGE:$SHA" -t "$IMAGE:latest" -f "$REPO_ROOT/opencode-source/Dockerfile" "$REPO_ROOT/opencode-source"

if [ "${1:-}" = "--no-push" ]; then
  echo "[build] done (not pushed)"
  exit 0
fi

# never print the token: pipe it straight into docker login
gh auth token | docker login ghcr.io -u "$OWNER" --password-stdin >/dev/null
docker push "$IMAGE:$SHA"
docker push "$IMAGE:latest"

echo "[build] pushed. Pin the compose file to this tag:"
echo "        image: $IMAGE:$SHA"
echo "[build] then deploy from Coolify; the host pulls instead of building."
