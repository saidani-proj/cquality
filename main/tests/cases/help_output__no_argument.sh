#!/usr/bin/env bash
# Case:   help_output.no_argument
# Command: cquality
# Context: 
# Expect:  says "Command must be specified", prints usage, code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "Command must be specified"
assert_contains "$out" "Usage"

echo "ok: help_output.no_argument"
