#!/usr/bin/env bash
# Case:   config_remove.default
# Command: cquality config remove ROOT_CONFIG default --force
# Context: 
# Expect:  removes ROOT_CONFIG/default
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" config remove "$root" default --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed configuration 'default'"
assert_file_missing "$root/default"

echo "ok: config_remove.default"
