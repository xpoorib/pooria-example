#!/usr/bin/env bash
# Run every project's test suite and print one line per project.
#
#   ./tests/run-all.sh            # all suites
#   ./tests/run-all.sh cms blog   # just the named projects
#
# Exit status is non-zero if any suite fails, which is what CI relies on.

set -uo pipefail

POR="${POR:-por}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v "$POR" >/dev/null 2>&1; then
  echo "error: '$POR' not found on PATH. Build the toolchain first:" >&2
  echo "  git clone https://github.com/xpoorib/pooria-language && cd pooria-language && make -j4" >&2
  exit 127
fi

if [ "$#" -gt 0 ]; then
  projects=("$@")
else
  projects=()
  for dir in projects/*/; do
    name="$(basename "$dir")"
    [ -d "projects/$name/tests" ] && projects+=("$name")
  done
fi

passed=0
failed=0
failed_names=()

printf '%-20s %s\n' "PROJECT" "RESULT"
printf '%-20s %s\n' "-------" "------"

for name in "${projects[@]}"; do
  if [ ! -d "projects/$name/tests" ]; then
    printf '%-20s %s\n' "$name" "no tests directory"
    failed=$((failed + 1))
    failed_names+=("$name")
    continue
  fi
  output="$("$POR" test "projects/$name/tests" 2>&1)"
  status=$?
  summary="$(printf '%s\n' "$output" | grep -E '^[0-9]+ passed' | tail -1)"
  if [ $status -eq 0 ]; then
    passed=$((passed + 1))
    printf '%-20s %s\n' "$name" "PASS  ${summary:-ok}"
  else
    failed=$((failed + 1))
    failed_names+=("$name")
    printf '%-20s %s\n' "$name" "FAIL  ${summary:-see output below}"
    printf '%s\n' "$output" | sed 's/^/    | /'
  fi
done

echo
echo "$passed passed, $failed failed  ·  ${#projects[@]} suites"
if [ "$failed" -ne 0 ]; then
  echo "failed: ${failed_names[*]}" >&2
  exit 1
fi
