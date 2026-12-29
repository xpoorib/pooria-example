#!/usr/bin/env bash
# Type-check every POORIA entry point and every framework module.
#
#   ./tools/check-all.sh
#
# Each project's src/main.pooria pulls in its whole module graph, so checking
# entry points covers applications; framework modules are checked on their own
# so a breakage is reported against the module that caused it.

set -uo pipefail
POR="${POR:-por}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

failed=0
count=0

echo "== framework modules"
for f in frameworks/*/*.pooria; do
  count=$((count + 1))
  out="$("$POR" check "$f" 2>&1)"
  if [ $? -ne 0 ]; then
    failed=$((failed + 1))
    echo "FAIL $f"
    printf '%s\n' "$out" | sed 's/^/    | /'
  fi
done

echo "== project entry points"
for f in projects/*/src/main.pooria examples/*.pooria; do
  count=$((count + 1))
  out="$("$POR" check "$f" 2>&1)"
  if [ $? -ne 0 ]; then
    failed=$((failed + 1))
    echo "FAIL $f"
    printf '%s\n' "$out" | sed 's/^/    | /'
  fi
done

echo
echo "checked $count files, $failed failure(s)"
[ "$failed" -eq 0 ] || exit 1
