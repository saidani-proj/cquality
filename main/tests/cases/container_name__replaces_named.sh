#!/usr/bin/env bash
# Case:   container_name.replaces_named
# Command: (see body)
# Context: a container with the requested name exists
# Expect:  replacement validation targets the named container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container demo stopped
seed_container cquality stopped
out="$("$CQUALITY" new "$root" -n demo 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "container 'demo' already exists; use --force"
assert_log_not_contains "docker container create"
grep -q '^demo:stopped' "$MOCK_STATE" || fail "named container should be untouched"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"

echo "ok: container_name.replaces_named"
