#!/usr/bin/env bash
# Case:   factory.default
# Command: cquality factory
# Context: 
# Expect:  docker run --name cquality -d -p 9000:9000 sonarqube
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: factory.default"
