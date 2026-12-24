#!/usr/bin/env bash
# Case:   container_name.factory_named
# Command: (see body)
# Context: -n is passed before the command
# Expect:  creates the named container through docker run
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" -n demo factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name demo -d -p 9000:9000 sonarqube"
grep -q '^demo:running' "$MOCK_STATE" || fail "named container not running"
grep -q '^cquality:' "$MOCK_STATE" && fail "default container should not be created"

echo "ok: container_name.factory_named"
