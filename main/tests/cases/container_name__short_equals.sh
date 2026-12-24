#!/usr/bin/env bash
# Case:   container_name.short_equals
# Command: cquality factory -n=demo
# Context: 
# Expect:  accepts -n=NAME
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory -n=demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name demo -d -p 9000:9000 sonarqube"
grep -q '^demo:running' "$MOCK_STATE" || fail "named container not running"

echo "ok: container_name.short_equals"
