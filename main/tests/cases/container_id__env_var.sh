#!/usr/bin/env bash
# Case:   container_id.env_var
# Command: (see body)
# Context: CQUALITY_ID=demo is exported
# Expect:  commands use the cquality-ID container name
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
export CQUALITY_ID=demo
out="$("$CQUALITY" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality-demo -d -p 9000:9000 sonarqube"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"

echo "ok: container_id.env_var"
