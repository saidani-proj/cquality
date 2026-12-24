#!/usr/bin/env bash
# Case:   factory.no_force_aborts
# Command: (see body)
# Context: a cquality container already exists and --force is absent
# Expect:  aborts with a --force hint, non-zero code, container untouched
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
out="$("$CQUALITY" factory 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "use --force"
assert_log_not_contains "docker run"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container should be untouched"

echo "ok: factory.no_force_aborts"
