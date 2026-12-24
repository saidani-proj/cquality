#!/usr/bin/env bash
# Case:   config_remove.missing
# Command: cquality config remove ROOT_CONFIG missing --force
# Context: 
# Expect:  "CONFIG_NAME 'missing' not found", non-zero code
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config remove "$root" missing --force 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "CONFIG_NAME 'missing' not found"

echo "ok: config_remove.missing"
