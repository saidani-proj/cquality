#!/usr/bin/env bash
# Case:   logs.follow
# Command: cquality logs -f
# Context: 
# Expect:  follows SonarQube logs
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
out="$("$CQUALITY" logs -f 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker logs -f cquality"

echo "ok: logs.follow"
