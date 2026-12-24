#!/usr/bin/env bash
# Case:   distribution.extracted_install
# Command: (see body)
# Context: 
# Expect:  archive extracts to a tree whose install.sh installs a working cquality
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
mkdir -p "$TEST_DIR/extract"
tar -xzf "$archive" -C "$TEST_DIR/extract"
out="$(cd "$TEST_DIR/extract" && ./install.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed cquality to"
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: distribution.extracted_install"
