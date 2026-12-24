#!/usr/bin/env bash
# Case:   config_list.empty
# Command: cquality config list ROOT_CONFIG
# Context: 
# Expect:  "no configurations found"
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config list "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "no configurations found"

echo "ok: config_list.empty"
