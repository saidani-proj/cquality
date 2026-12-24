#!/usr/bin/env bash
# Case:   stop.default
# Command: cquality stop
# Context: 
# Expect:  docker stop cquality, container stopped
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
out="$("$CQUALITY" stop 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Stop cquality container..."
assert_log_contains "docker stop cquality"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "container not stopped"

echo "ok: stop.default"
