#!/usr/bin/env bash
# Case:   container_name.missing_short_value
# Command: cquality factory -n
# Context: 
# Expect:  "option '-n' requires a value", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory -n 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "option '-n' requires a value"

echo "ok: container_name.missing_short_value"
