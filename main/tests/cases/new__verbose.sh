#!/usr/bin/env bash
# Case:   new.verbose
# Command: cquality new ROOT_CONFIG --force --verbose
# Context: 
# Expect:  prints verbose steps
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --force --verbose 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "verbose: starting new container"

echo "ok: new.verbose"
