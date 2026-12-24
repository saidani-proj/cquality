#!/usr/bin/env bash
# Case:   command_help.new
# Command: cquality new --help
# Context: 
# Expect:  "Usage : cquality new", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" new --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality new"
assert_contains "$out" "Usage"

echo "ok: command_help.new"
