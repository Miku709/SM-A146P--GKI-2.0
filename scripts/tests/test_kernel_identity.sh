#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/scripts/kernel_identity.sh"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

write_makefile() {
    cat > "$1" <<EOF
VERSION = 6
PATCHLEVEL = 6
SUBLEVEL = $2
EOF
}

write_makefile "$TMP_DIR/Makefile" 89

[[ "$(kernel_source_validate_makefile 6.6.89 "$TMP_DIR/Makefile")" == 6.6.89 ]]

RELEASE_89="6.6.89$(kernel_source_localversion 6.6.89)"
[[ "$RELEASE_89" == 6.6.89-A146PXXSMEZK1-dirty-MAJESTY ]]

write_makefile "$TMP_DIR/Makefile-other" 90
if kernel_source_validate_makefile 6.6.89 "$TMP_DIR/Makefile-other" >/dev/null 2>&1; then
    echo "Mismatched kernel source version was accepted" >&2
    exit 1
fi
if kernel_source_expected_version unsupported >/dev/null 2>&1; then
    echo "Unsupported kernel source was accepted" >&2
    exit 1
fi
if KERNEL_SOURCE=unsupported KERNEL_VERSION=unsupported \
    bash "$ROOT/scripts/build_ksu.sh" >/dev/null 2>&1; then
    echo "An unsupported kernel source was accepted" >&2
    exit 1
fi

echo "The supported kernel source and release identity passed"
