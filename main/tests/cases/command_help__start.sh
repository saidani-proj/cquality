#!/usr/bin/env bash
# Case:   command_help.start
# Command: cquality start --help
# Context: 
# Expect:  "Usage : cquality start", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" start --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality start"
assert_contains "$out" "Usage"

echo "ok: command_help.start"
