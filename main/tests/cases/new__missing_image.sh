#!/usr/bin/env bash
# Case:   new.missing_image
# Command: (see body)
# Context: ROOT_CONFIG/CONFIG_NAME archives are missing
# Expect:  validation fails before creating the container, non-zero code
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; mkdir -p "$root/default"
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --force 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "missing archive"
assert_log_not_contains "docker container create"
assert_log_not_contains "docker start cquality"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "existing container should be untouched"

echo "ok: new.missing_image"
