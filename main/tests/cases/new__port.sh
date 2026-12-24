#!/usr/bin/env bash
# Case:   new.port
# Command: cquality new ROOT_CONFIG --port 9100
# Context: 
# Expect:  -p 9100:9000 present
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --port 9100 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "-p 9100:9000"

echo "ok: new.port"
