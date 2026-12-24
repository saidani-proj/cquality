#!/usr/bin/env bash
# Case:   launcher.runs_jar
# Command: ./qstatus.sh --version
# Context: jar is next to the launcher
# Expect:  calls java -jar and prints "1.0.0", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$LAUNCHER" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
assert_contains "$(cat "$MOCK_JAVA_LOG")" "-jar"

echo "ok: launcher.runs_jar"
