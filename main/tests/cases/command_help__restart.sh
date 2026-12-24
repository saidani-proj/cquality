#!/usr/bin/env bash
# Case:   command_help.restart
# Command: cquality restart --help
# Context: 
# Expect:  "Usage : cquality restart", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" restart --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality restart"
assert_contains "$out" "Usage"

echo "ok: command_help.restart"
