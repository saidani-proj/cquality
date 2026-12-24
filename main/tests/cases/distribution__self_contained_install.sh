#!/usr/bin/env bash
# Case:   distribution.self_contained_install
# Command: ./dist/cquality-1.0.0-install.sh
# Context: 
# Expect:  builds a single-file installer that installs cquality without an archive next to it
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
mkdir -p "$TEST_DIR/solo"
cp "$installer" "$TEST_DIR/solo/"
out="$(cd "$TEST_DIR/solo" && ./"$(basename "$installer")" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed cquality to"
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: distribution.self_contained_install"
