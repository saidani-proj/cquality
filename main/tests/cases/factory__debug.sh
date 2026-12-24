#!/usr/bin/env bash
# Case:   factory.debug
# Command: cquality factory --debug
# Context: 
# Expect:  runs attached without -d
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --debug 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -p 9000:9000 sonarqube"
assert_contains "$out" "FAKE_ATTACH"

echo "ok: factory.debug"
