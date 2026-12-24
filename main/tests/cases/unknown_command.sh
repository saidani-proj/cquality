#!/usr/bin/env bash
# Case:   unknown_command
# Command: cquality foobar
# Context: 
# Expect:  "Unknown command 'foobar'", lists accepted commands, prints usage, code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" foobar 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "Unknown command 'foobar'"
assert_contains "$out" "Usage"

echo "ok: unknown_command"
