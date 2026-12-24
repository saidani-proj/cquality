#!/usr/bin/env bash
# Case:   new.missing_option_value
# Command: cquality new ROOT_CONFIG --port
# Context: 
# Expect:  "option '--port' requires a value", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" new ROOT_CONFIG --port 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "option '--port' requires a value"

echo "ok: new.missing_option_value"
