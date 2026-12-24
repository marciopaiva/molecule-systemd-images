#!/bin/bash
# Build all supported images, or only the given distributions.
# Usage: ./scripts/build-all.sh [--all] [CONTAINER_ENGINE=docker] [os ...]
#   --all  also build frozen (end-of-life) releases

set -euo pipefail
cd "$(dirname "$0")/.."

select=()
for arg in "$@"; do
    case "$arg" in
        CONTAINER_ENGINE=* | REGISTRY=* | NAMESPACE=*) export "${arg?}" ;;
        *) select+=("$arg") ;;
    esac
done

list=$(python3 scripts/images.py list "${select[@]}")
if [ -z "$list" ]; then
    echo "Nothing to build: only frozen releases match. Add --all to build them." >&2
    exit 1
fi
total=0
failed=()
while read -r os version; do
    total=$((total + 1))
    ./scripts/build-image.sh "$os" "$version" </dev/null || failed+=("${os}:${version}")
done <<<"$list"

echo "Built $((total - ${#failed[@]}))/${total} images"
if [ ${#failed[@]} -gt 0 ]; then
    echo "❌ Failed: ${failed[*]}" >&2
    exit 1
fi
