#!/usr/bin/env bash
# Case:   command_help.list
# Command: cquality list --help
# Context: 
# Expect:  "Usage : cquality list", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" list --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality list"
assert_contains "$out" "Usage"

echo "ok: command_help.list"
