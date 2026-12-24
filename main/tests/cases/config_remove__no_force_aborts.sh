#!/usr/bin/env bash
# Case:   config_remove.no_force_aborts
# Command: cquality config remove ROOT_CONFIG default
# Context: non-interactive shell and no --force
# Expect:  refuses to remove without --force, directory preserved
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" config remove "$root" default 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "without --force"
assert_file_exists "$root/default/conf.tar.gz"

echo "ok: config_remove.no_force_aborts"
