#!/bin/bash
# Run the real Molecule scenario in tests/molecule against one local image.
#
# The Python in the image decides which ansible-core works, and that decides
# which Python is needed here:
#   image 3.6 to 3.8    ansible-core 2.16      Python 3.11 or 3.12
#   image 3.9 to 3.14   current ansible-core   Python 3.12 or newer
#   image 3.15          ansible-core >= 2.22   Python 3.13 or newer
# Set MOLECULE_VENV to reuse an existing virtualenv.

set -euo pipefail

CONTAINER_ENGINE="${CONTAINER_ENGINE:-podman}"
REGISTRY="${REGISTRY:-docker.io}"
NAMESPACE="${NAMESPACE:-mpaivabarbosa}"

if [ $# -ne 2 ]; then
    echo "Usage: $0 <os> <version>"
    echo "Example: $0 rockylinux 8"
    exit 1
fi

ROOT=$(cd "$(dirname "$0")/.." && pwd)
export TEST_IMAGE="${REGISTRY}/${NAMESPACE}/molecule-systemd-$1:$2"
export TEST_NAME="molecule-$1-${2//./-}"

MINOR=$("$CONTAINER_ENGINE" run --rm "$TEST_IMAGE" python3 -c 'import sys; print(sys.version_info[1])')
if [ "$MINOR" -lt 9 ]; then
    CORE="ansible-core==2.16.*" PYTHONS="python3.12 python3.11"
elif [ "$MINOR" -lt 15 ]; then
    CORE="ansible-core>=2.20" PYTHONS="python3.14 python3.13 python3.12"
else
    CORE="ansible-core>=2.22" PYTHONS="python3.14 python3.13"
fi
echo "🧪 ${TEST_IMAGE}: Python 3.${MINOR}, using ${CORE}"

if [ -z "${MOLECULE_VENV:-}" ]; then
    PYTHON=""
    for candidate in $PYTHONS; do
        if command -v "$candidate" >/dev/null; then PYTHON=$candidate; break; fi
    done
    [ -n "$PYTHON" ] || { echo "❌ ${CORE} needs one of: ${PYTHONS}" >&2; exit 1; }
    MOLECULE_VENV=$(mktemp -d)
    trap 'rm -rf "$MOLECULE_VENV"' EXIT
    "$PYTHON" -m venv "$MOLECULE_VENV"
    "$MOLECULE_VENV/bin/pip" install -q molecule 'molecule-plugins[podman]' "$CORE"
    # Galaxy can be down for longer than it is worth waiting, so fall back to GitHub
    for delay in 15 30 0; do
        "$MOLECULE_VENV/bin/ansible-galaxy" collection install -r "$ROOT/examples/requirements.yml" && break
        echo "⚠️ Ansible Galaxy failed, installing the collections from GitHub" >&2
        "$MOLECULE_VENV/bin/ansible-galaxy" collection install --no-deps -r "$ROOT/tests/requirements-github.yml" && break
        [ "$delay" -gt 0 ] || { echo "❌ Could not install the Ansible collections" >&2; exit 1; }
        echo "⚠️ GitHub failed too, trying again in ${delay}s" >&2
        sleep "$delay"
    done
fi
export PATH="$MOLECULE_VENV/bin:$PATH"

cd "$ROOT/tests"
molecule test
echo "🎉 Molecule scenario passed for ${TEST_IMAGE}"
