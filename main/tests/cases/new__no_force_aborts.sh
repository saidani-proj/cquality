#!/usr/bin/env bash
# Case:   new.no_force_aborts
# Command: (see body)
# Context: a cquality container already exists and --force is absent
# Expect:  aborts with a --force hint, non-zero code, container untouched
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
out="$("$CQUALITY" new "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "use --force"
assert_log_not_contains "docker container create"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "container should be untouched"

echo "ok: new.no_force_aborts"
