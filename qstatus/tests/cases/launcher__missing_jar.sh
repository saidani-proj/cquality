#!/usr/bin/env bash
# Case:   launcher.missing_jar
# Command: ./qstatus.sh
# Context: no jar in the directory
# Expect:  "jar not found", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
mkdir -p "$TEST_DIR/app"
cp "$LAUNCHER" "$TEST_DIR/app/"
out="$("$TEST_DIR/app/qstatus.sh" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "jar not found"

echo "ok: launcher.missing_jar"
