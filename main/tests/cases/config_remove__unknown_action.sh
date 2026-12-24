#!/usr/bin/env bash
# Case:   config_remove.unknown_action
# Command: cquality config bogus ROOT_CONFIG
# Context: 
# Expect:  "Unknown config command 'bogus'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" config bogus ROOT_CONFIG 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "Unknown config command 'bogus'"

echo "ok: config_remove.unknown_action"
