#!/usr/bin/env bash
# Case:   container_id.replaces_with_id
# Command: (see body)
# Context: a cquality-ID container exists
# Expect:  replacement validation targets the cquality-ID container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality-demo stopped
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --id demo 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "container 'cquality-demo' already exists; use --force"
assert_log_not_contains "docker container create"
grep -q '^cquality-demo:stopped' "$MOCK_STATE" || fail "identified container should be untouched"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"

echo "ok: container_id.replaces_with_id"
