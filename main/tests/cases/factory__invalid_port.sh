#!/usr/bin/env bash
# Case:   factory.invalid_port
# Command: cquality factory --port 70000
# Context: 
# Expect:  "invalid port '70000'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --port 70000 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "invalid port '70000'"

echo "ok: factory.invalid_port"
