#!/usr/bin/env bash
# Case:   help_output.flag_help
# Command: cquality --help
# Context: 
# Expect:  prints usage, code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage"

echo "ok: help_output.flag_help"
