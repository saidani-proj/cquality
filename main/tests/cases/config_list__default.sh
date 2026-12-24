#!/usr/bin/env bash
# Case:   config_list.default
# Command: cquality config list ROOT_CONFIG
# Context: 
# Expect:  lists default and hotspot
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default; make_image_root "$root" hotspot
out="$("$CQUALITY" config list "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "default"
assert_contains "$out" "hotspot"

echo "ok: config_list.default"
