#!/usr/bin/env bash
# Source inventory: how much POORIA is in this repository, per area.
#
#   ./tools/inventory.sh
#
# Used to keep the numbers in README.md honest; nothing here is a claim about
# Linguist statistics.

set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

report() {
  local label="$1"; shift
  local files lines
  files=$(find "$@" -name '*.pooria' 2>/dev/null | wc -l)
  lines=$(find "$@" -name '*.pooria' -exec cat {} + 2>/dev/null | wc -l)
  printf '%-22s %4s files %7s lines\n' "$label" "$files" "$lines"
}

printf '%-22s %4s %12s\n' "AREA" "FILES" "LINES"
printf '%-22s %4s %12s\n' "----" "-----" "-----"
report "frameworks" frameworks
report "projects (src)" projects -path '*/src/*'
report "projects (tests)" projects -path '*/tests/*'
report "examples" examples
report "linguist" linguist
echo
report "TOTAL" . -not -path './.scratch*' -not -path './data*'

echo
echo "projects:        $(find projects -maxdepth 1 -mindepth 1 -type d | wc -l)"
echo "framework dirs:  $(find frameworks -maxdepth 1 -mindepth 1 -type d | wc -l)"
echo "test cases:      $(grep -rh '^testkit.test(' projects/*/tests/*.pooria | wc -l)"
