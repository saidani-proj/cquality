#!/usr/bin/env bash
# Case:   command_help.logs
# Command: cquality logs --help
# Context: 
# Expect:  "Usage : cquality logs", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" logs --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality logs"
assert_contains "$out" "Usage"

echo "ok: command_help.logs"
