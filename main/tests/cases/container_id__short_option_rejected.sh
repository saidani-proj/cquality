#!/usr/bin/env bash
# Case:   container_id.short_option_rejected
# Command: cquality factory -i demo
# Context: 
# Expect:  "unknown option '-i'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory -i demo 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "unknown option '-i'"

echo "ok: container_id.short_option_rejected"
