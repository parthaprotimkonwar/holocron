# Shared helpers for the script tests. Each test runs against a throwaway HOME.
set -u
REPO=$(cd "$(dirname "$0")/.." && pwd -P)
FAILS=0
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

pass() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; FAILS=$((FAILS + 1)); }
check() { # check <name> <command...>
  name=$1; shift
  if "$@" >/dev/null; then pass "$name"; else fail "$name"; fi
}
new_home() { d=$(mktemp -d "$TMP/home.XXXX"); echo "$d"; }
done_tests() { [ "$FAILS" = 0 ] && echo "all passed" || { echo "$FAILS failed"; exit 1; }; }
