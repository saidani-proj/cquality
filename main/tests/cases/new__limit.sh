#!/usr/bin/env bash
# Case:   new.limit
# Command: cquality new ROOT_CONFIG --limit 850m
# Context: 
# Expect:  -m 850m present
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --limit 850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "-m 850m"

echo "ok: new.limit"
