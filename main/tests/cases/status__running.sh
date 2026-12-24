#!/usr/bin/env bash
# Case:   status.running
# Command: cquality status
# Context: 
# Expect:  "cquality: running", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
out="$("$CQUALITY" status 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "cquality: running"

echo "ok: status.running"
