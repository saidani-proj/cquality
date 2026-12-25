#!/usr/bin/env bash
# Case:   container_id.invalid_id
# Command: cquality factory --id ../escape
# Context: 
# Expect:  "invalid container name", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --id ../escape 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "invalid container name"

echo "ok: container_id.invalid_id"
