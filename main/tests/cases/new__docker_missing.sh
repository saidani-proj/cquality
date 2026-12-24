#!/usr/bin/env bash
# Case:   new.docker_missing
# Command: (see body)
# Context: docker not installed
# Expect:  error propagated, non-zero code
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
export DOCKER_ABSENT=1
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "docker"

echo "ok: new.docker_missing"
