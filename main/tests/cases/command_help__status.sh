#!/usr/bin/env bash
# Case:   command_help.status
# Command: cquality status --help
# Context: 
# Expect:  "Usage : cquality status", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" status --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality status"
assert_contains "$out" "Usage"

echo "ok: command_help.status"
