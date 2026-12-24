#!/usr/bin/env bash
# Case:   command_help.factory
# Command: cquality factory --help
# Context: 
# Expect:  "Usage : cquality factory", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality factory"
assert_contains "$out" "Usage"

echo "ok: command_help.factory"
