#!/usr/bin/env bash
# Case:   container_name.invalid_name
# Command: cquality factory --name ../escape
# Context: 
# Expect:  "invalid container name", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --name ../escape 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "invalid container name"

echo "ok: container_name.invalid_name"
