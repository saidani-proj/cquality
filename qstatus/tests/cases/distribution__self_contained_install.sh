#!/usr/bin/env bash
# Case:   distribution.self_contained_install
# Command: (see body)
# Context: the single-file installer is run alone
# Expect:  installs and qstatus --version works
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
archive="$(built_archive)"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
mkdir -p "$TEST_DIR/solo"
cp "$installer" "$TEST_DIR/solo/"
out="$(cd "$TEST_DIR/solo" && ./"$(basename "$installer")" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_file_exists "$HOME/.local/lib/qstatus/bin/$JAR_NAME"
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: distribution.self_contained_install"
