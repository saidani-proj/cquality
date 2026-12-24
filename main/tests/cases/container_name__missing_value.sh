#!/usr/bin/env bash
# Case:   container_name.missing_value
# Command: cquality factory --name
# Context: 
# Expect:  "option '--name' requires a value", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --name 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "option '--name' requires a value"

echo "ok: container_name.missing_value"
