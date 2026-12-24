#!/usr/bin/env bash
# Case:   command_help.config
# Command: cquality config --help
# Context: 
# Expect:  "Usage : cquality config save", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" config --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage : cquality config save"
assert_contains "$out" "Usage"

echo "ok: command_help.config"
