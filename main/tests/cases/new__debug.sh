#!/usr/bin/env bash
# Case:   new.debug
# Command: cquality new ROOT_CONFIG --debug
# Context: 
# Expect:  starts the container attached with -ai
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --debug 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start -ai cquality"
assert_contains "$out" "FAKE_ATTACH"

echo "ok: new.debug"
