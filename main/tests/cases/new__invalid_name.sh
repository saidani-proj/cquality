#!/usr/bin/env bash
# Case:   new.invalid_name
# Command: cquality new ROOT_CONFIG ../escape
# Context: 
# Expect:  "invalid CONFIG_NAME", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" new ROOT_CONFIG ../escape 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "invalid CONFIG_NAME"

echo "ok: new.invalid_name"
