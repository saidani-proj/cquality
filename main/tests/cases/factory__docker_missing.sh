#!/usr/bin/env bash
# Case:   factory.docker_missing
# Command: (see body)
# Context: docker not installed
# Expect:  error propagated, non-zero code
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
export DOCKER_ABSENT=1
setup_env
out="$("$CQUALITY" factory 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "docker"

echo "ok: factory.docker_missing"
