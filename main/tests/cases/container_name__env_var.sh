#!/usr/bin/env bash
# Case:   container_name.env_var
# Command: (see body)
# Context: CQUALITY_CONTAINER=demo is exported
# Expect:  commands use the environment container name
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
export CQUALITY_CONTAINER=demo
out="$("$CQUALITY" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name demo -d -p 9000:9000 sonarqube"
grep -q '^demo:running' "$MOCK_STATE" || fail "named container not running"

echo "ok: container_name.env_var"
