#!/usr/bin/env bash
# Case:   list.empty
# Command: cquality list
# Context: 
# Expect:  "no containers found", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" list 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "no containers found"

echo "ok: list.empty"
