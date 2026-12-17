#!/usr/bin/env bash
# Offline tests: no network or GitHub sign-in needed.
set -euo pipefail
cd "$(dirname "$0")/.."

# shellcheck source=gh-achievements
source ./gh-achievements

failures=0
check() { # description, expected, actual
  if [[ "$2" == "$3" ]]; then
    echo "ok   - $1"
  else
    echo "FAIL - $1"
    echo "       expected: $(printf '%q' "$2")"
    echo "       actual:   $(printf '%q' "$3")"
    failures=$((failures + 1))
  fi
}

earned="$(parse_earned <tests/fixtures/achievements.html)"
check "parses each badge once, in page order, with its tier" \
  "$(printf 'Pull Shark\t3\nQuickdraw\t1\nStarstruck\t2\nArctic Code Vault Contributor\t1')" \
  "$earned"

check "tier_of returns the earned tier" "3" "$(tier_of "Pull Shark")"
check "tier_of returns 1 for one-time badges" "1" "$(tier_of "Quickdraw")"
check "tier_of returns 0 for badges not earned" "0" "$(tier_of "Galaxy Brain")"

check "parse_earned prints nothing for a page without badges" "" \
  "$(echo '<html><body>No achievements</body></html>' | parse_earned || true)"

check "json_str escapes quotes and backslashes" '"say \"hi\" \\ bye"' \
  "$(json_str 'say "hi" \ bye')"

for name in octocat a mona-lisa user123 "$(printf 'a%.0s' {1..39})"; do
  check "valid_username accepts '${name:0:12}'" "yes" "$(valid_username "$name" && echo yes || echo no)"
done
for name in "" -mona mona- mona--lisa "mona lisa" "a/b" "x?tab=1" "$(printf 'a%.0s' {1..40})"; do
  check "valid_username rejects '${name:0:12}'" "no" "$(valid_username "$name" && echo yes || echo no)"
done

if [[ "$failures" -gt 0 ]]; then
  echo "$failures test(s) failed"
  exit 1
fi
echo "all tests passed"
