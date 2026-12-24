#!/usr/bin/env bash
# Case:   command_help.stop
# Command: cquality stop --help
# Context: 
# Expect:  "Usage : cquality stop", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" stop --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality stop"
assert_contains "$out" "Usage"

echo "ok: command_help.stop"
