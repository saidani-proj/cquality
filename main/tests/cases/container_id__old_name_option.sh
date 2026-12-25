#!/usr/bin/env bash
# Case:   container_id.old_name_option
# Command: cquality factory --name demo
# Context: 
# Expect:  "unknown option '--name'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --name demo 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "unknown option '--name'"

echo "ok: container_id.old_name_option"
