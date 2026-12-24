#!/usr/bin/env bash
# Case:   container_name.lifecycle
# Command: (see body)
# Context: a named container exists
# Expect:  start, stop, restart, status and logs use the named container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container demo stopped
seed_container cquality stopped
out="$("$CQUALITY" -n demo start 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start demo"
grep -q '^demo:running' "$MOCK_STATE" || fail "named container not started"
out="$("$CQUALITY" stop --name demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop demo"
grep -q '^demo:stopped' "$MOCK_STATE" || fail "named container not stopped"
out="$("$CQUALITY" restart -n=demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker restart demo"
grep -q '^demo:running' "$MOCK_STATE" || fail "named container not restarted"
out="$("$CQUALITY" status --name demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "demo: running"
out="$("$CQUALITY" -n demo logs 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker logs demo"
assert_log_not_contains "docker start cquality"
assert_log_not_contains "docker stop cquality"
assert_log_not_contains "docker restart cquality"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"

echo "ok: container_name.lifecycle"
