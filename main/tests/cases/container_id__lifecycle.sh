#!/usr/bin/env bash
# Case:   container_id.lifecycle
# Command: (see body)
# Context: a cquality-ID container exists
# Expect:  start, stop, restart, status and logs use the cquality-ID container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality-demo stopped
seed_container cquality stopped
out="$("$CQUALITY" --id demo start 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start cquality-demo"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not started"
out="$("$CQUALITY" stop --id demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality-demo"
grep -q '^cquality-demo:stopped' "$MOCK_STATE" || fail "identified container not stopped"
out="$("$CQUALITY" restart --id=demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker restart cquality-demo"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not restarted"
out="$("$CQUALITY" status --id demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "cquality-demo: running"
out="$("$CQUALITY" --id demo logs 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker logs cquality-demo"
for cmd in "docker start cquality" "docker stop cquality" "docker restart cquality"; do
    grep -qx "$cmd" "$MOCK_DOCKER_LOG" && fail "default container should be untouched"
done
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"

echo "ok: container_id.lifecycle"
