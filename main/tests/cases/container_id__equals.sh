#!/usr/bin/env bash
# Case:   container_id.equals
# Command: cquality factory --id=demo
# Context: 
# Expect:  accepts --id=ID and names the container cquality-ID
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --id=demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality-demo -d -p 9000:9000 sonarqube"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"

echo "ok: container_id.equals"
