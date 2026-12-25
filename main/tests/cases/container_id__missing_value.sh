#!/usr/bin/env bash
# Case:   container_id.missing_value
# Command: cquality factory --id
# Context: 
# Expect:  "option '--id' requires a value", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --id 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "option '--id' requires a value"

echo "ok: container_id.missing_value"
