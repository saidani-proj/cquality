#!/usr/bin/env bash
# Case:   logs.missing
# Command: (see body)
# Context: no container exists
# Expect:  docker error, non-zero code
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" logs 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "does not exist"

echo "ok: logs.missing"
