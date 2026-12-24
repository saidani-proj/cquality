#!/usr/bin/env bash
# Case:   start.default
# Command: cquality start
# Context: 
# Expect:  docker start cquality, container running
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality stopped
out="$("$CQUALITY" start 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Start cquality container..."
assert_log_contains "docker start cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: start.default"
