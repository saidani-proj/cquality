#!/usr/bin/env bash
# Case:   new.invalid_port
# Command: cquality new ROOT_CONFIG --port abc
# Context: 
# Expect:  "invalid port 'abc'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" new ROOT_CONFIG --port abc 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "invalid port 'abc'"

echo "ok: new.invalid_port"
