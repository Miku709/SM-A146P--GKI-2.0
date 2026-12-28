#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORKFLOW="$ROOT/.github/workflows/build-kernel.yml"
BUILD="$ROOT/scripts/build_ksu.sh"

grep -Fq 'options: ["6.6.89"]' "$WORKFLOW"
grep -Fq 'kernel_source: ["6.6.89"]' "$WORKFLOW"
grep -Fq "ksu: \${{ fromJSON(inputs.ksu == 'all' && '[\"next\",\"finasu\",\"sukisu\",\"kazesu\",\"bakasu\"]'" "$WORKFLOW"
grep -Fq 'fail-fast: false' "$WORKFLOW"
grep -Fq 'performance_profile:' "$WORKFLOW"
grep -Fq "EXTRA_CONFIG: \${{ inputs.performance_profile == 'performance' && 'scripts/configs/performance.config' || '' }}" "$WORKFLOW"
grep -Fq 'droidspaces:' "$WORKFLOW"
grep -Fq 'FEATURE_DROIDSPACES: ${{ inputs.droidspaces' "$WORKFLOW"
grep -Fq 'name: SM-A146P-${{ matrix.kernel_source }}-${{ env.ROOT_LABEL }}-BUILD-MANIFEST' "$WORKFLOW"
grep -Fq 'pattern: SM-A146P-*.zip' "$WORKFLOW"
grep -Fq 'merge-multiple: true' "$WORKFLOW"
grep -Fq 'KERNEL_SOURCE="${KERNEL_SOURCE:-6.6.89}"' "$BUILD"
grep -Fq 'Only kernel source 6.6.89 is supported' "$BUILD"

managers=(next finasu sukisu kazesu bakasu)
combinations=()
for manager in "${managers[@]}"; do
    combinations+=("6.6.89|$manager")
done

[[ "${#combinations[@]}" -eq 5 ]]
[[ "${combinations[0]}" == '6.6.89|next' ]]
[[ "${combinations[4]}" == '6.6.89|bakasu' ]]
[[ "$(printf '%s\n' "${combinations[@]}" | sort -u | wc -l)" -eq 5 ]]

echo "The 6.6.89 workflow matrix contains all five root flavors"
