#!/usr/bin/env bash
# Case:   distribution.extracted_install
# Command: (see body)
# Context: the archive is extracted and install.sh is run
# Expect:  installs and qstatus --version works
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
archive="$(built_archive)"
mkdir -p "$TEST_DIR/extract"
tar -xzf "$archive" -C "$TEST_DIR/extract"
out="$(cd "$TEST_DIR/extract" && ./install.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_file_exists "$HOME/.local/lib/qstatus/bin/$JAR_NAME"
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: distribution.extracted_install"
