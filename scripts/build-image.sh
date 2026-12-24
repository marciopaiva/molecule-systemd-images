#!/bin/bash
# Build one image from versions.json.

set -euo pipefail

CONTAINER_ENGINE="${CONTAINER_ENGINE:-podman}"
REGISTRY="${REGISTRY:-docker.io}"
NAMESPACE="${NAMESPACE:-mpaivabarbosa}"

if [ $# -ne 2 ]; then
    echo "Usage: $0 <os> <version>"
    echo "Example: $0 ubuntu 24.04"
    exit 1
fi

cd "$(dirname "$0")/.."
INFO=$(python3 scripts/images.py show "$1" "$2")
read -r FAMILY BASE LATEST <<<"$INFO"
IMAGE="${REGISTRY}/${NAMESPACE}/molecule-systemd-$1"

"$CONTAINER_ENGINE" build -t "${IMAGE}:$2" --build-arg "BASE_IMAGE=${BASE}" \
    --label "org.opencontainers.image.title=molecule-systemd-$1" \
    --label "org.opencontainers.image.version=$2" "images/${FAMILY}"
if [ "$LATEST" = true ] && [ "$2" != latest ]; then
    "$CONTAINER_ENGINE" tag "${IMAGE}:$2" "${IMAGE}:latest"
fi
echo "✅ Built ${IMAGE}:$2"
