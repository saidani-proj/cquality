#!/usr/bin/env bash
# Case:   start.debug
# Command: cquality start --debug
# Context: 
# Expect:  docker start -ai cquality
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality stopped
out="$("$CQUALITY" start --debug 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start -ai cquality"
assert_contains "$out" "FAKE_ATTACH"

echo "ok: start.debug"
