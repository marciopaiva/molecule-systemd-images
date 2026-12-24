#!/bin/bash
# Smoke test one image: systemd boots, sudo works, expected tools are present.

set -euo pipefail

CONTAINER_ENGINE="${CONTAINER_ENGINE:-podman}"
REGISTRY="${REGISTRY:-docker.io}"
NAMESPACE="${NAMESPACE:-mpaivabarbosa}"

if [ $# -ne 2 ]; then
    echo "Usage: $0 <os> <version>"
    echo "Example: $0 ubuntu 24.04"
    exit 1
fi

OS=$1
VERSION=$2
IMAGE="${REGISTRY}/${NAMESPACE}/molecule-systemd-${OS}:${VERSION}"
CONTAINER="smoketest-${OS}-${VERSION}-$$"

cleanup() { "$CONTAINER_ENGINE" rm -f "$CONTAINER" >/dev/null 2>&1 || true; }
trap cleanup EXIT

fail() {
    echo "❌ ${IMAGE}: $1" >&2
    [ -n "${GITHUB_ACTIONS:-}" ] && echo "::error::${OS}:${VERSION}: $1"
    "$CONTAINER_ENGINE" logs "$CONTAINER" 2>&1 | tail -30 >&2 || true
    exit 1
}

echo "🧪 Testing image: ${IMAGE}"
"$CONTAINER_ENGINE" run -d --name "$CONTAINER" --privileged \
    -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /tmp --tmpfs /run \
    "$IMAGE" >/dev/null || fail "container did not start"

STATUS=""
for _ in $(seq 1 30); do
    STATUS=$("$CONTAINER_ENGINE" exec "$CONTAINER" systemctl is-system-running 2>/dev/null || true)
    case "$STATUS" in running | degraded) break ;; esac
    sleep 2
done
case "$STATUS" in
    running | degraded) echo "✅ systemd is up (${STATUS})" ;;
    *) fail "systemd did not reach a ready state (last status: ${STATUS:-none})" ;;
esac

WHO=$("$CONTAINER_ENGINE" exec "$CONTAINER" su - ansible -c "sudo -n whoami" 2>&1 || true)
[ "$WHO" = root ] || fail "passwordless sudo for ansible failed: ${WHO}"
echo "✅ passwordless sudo for the ansible user"

for tool in python3 pip3 sudo su bash vim ip ps sysctl systemctl; do
    "$CONTAINER_ENGINE" exec "$CONTAINER" bash -c "command -v $tool" >/dev/null || fail "missing command: $tool"
done
echo "✅ expected tools present, $("$CONTAINER_ENGINE" exec "$CONTAINER" python3 --version)"

echo "🎉 All tests passed for ${IMAGE}"
