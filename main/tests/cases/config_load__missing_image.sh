#!/usr/bin/env bash
# Case:   config_load.missing_image
# Command: (see body)
# Context: ROOT_CONFIG/default archives are missing
# Expect:  missing archive error, non-zero code
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; mkdir -p "$root/default"
seed_container cquality stopped
out="$("$CQUALITY" config load "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "missing archive"
assert_file_missing "$MOCK_CONTAINER_DIR/opt/sonarqube/conf.tar.gz"

echo "ok: config_load.missing_image"
