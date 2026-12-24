#!/usr/bin/env bash
# Case:   logs.default
# Command: cquality logs
# Context: 
# Expect:  prints SonarQube logs
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
out="$("$CQUALITY" logs 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "fake sonarqube log for cquality"
assert_log_contains "docker logs cquality"

echo "ok: logs.default"
