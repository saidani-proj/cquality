#!/usr/bin/env bash
# Case:   status.missing
# Command: (see body)
# Context: no container exists
# Expect:  "cquality: not found", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" status 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "cquality: not found"

echo "ok: status.missing"
