#!/usr/bin/env bash
# Case:   new.missing_image_no_verify
# Command: (see body)
# Context: ROOT_CONFIG/CONFIG_NAME archives are missing and --no-verify is used
# Expect:  container is created, the copy fails, cleanup removes the container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; mkdir -p "$root/default"
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --force --no-verify 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_log_contains "docker container create"
assert_log_not_contains "docker start cquality"
grep -q '^cquality:' "$MOCK_STATE" && fail "failed container should be cleaned up"

echo "ok: new.missing_image_no_verify"
