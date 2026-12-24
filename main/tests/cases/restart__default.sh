#!/usr/bin/env bash
# Case:   restart.default
# Command: cquality restart
# Context: 
# Expect:  docker restart cquality, container running
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality stopped
out="$("$CQUALITY" restart 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker restart cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: restart.default"
