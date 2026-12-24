#!/bin/bash
# Check that the Dockerfiles, the CI matrix, the Makefile and README.md agree
# on the list of supported images. Exits 1 when something is out of step.

set -euo pipefail
cd "$(dirname "$0")/.."

on_disk() { find images -name Dockerfile | awk -F/ '{print $(NF-2) ":" $(NF-1)}' | sort; }
in_ci() { sed -nE 's/^ *- \{ os: ([a-z]+), version: "([^"]+)".*/\1:\2/p' .github/workflows/build.yml | sort; }
in_make() { grep -oE 'molecule-systemd-[a-z]+:[0-9a-z.]+ \.$' Makefile | sed -E 's/molecule-systemd-(.*) \./\1/' | sort; }

total=$(on_disk | wc -l)
echo "Images: ${total}"
on_disk | cut -d: -f1 | uniq -c

status=0
diff <(on_disk) <(in_ci) || { echo "❌ .github/workflows/build.yml differs from images/"; status=1; }
diff <(on_disk) <(in_make) || { echo "❌ Makefile differs from images/"; status=1; }
grep -q "^\*\*${total} container images\*\*" README.md || { echo "❌ README.md does not say ${total} images"; status=1; }
[ $status -eq 0 ] && echo "✅ Everything agrees"
exit $status
