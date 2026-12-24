#!/usr/bin/env bash
# Case:   launcher.picks_latest
# Command: ./qstatus.sh --version
# Context: two versions of the jar are present
# Expect:  runs the jar with the highest version
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
mkdir -p "$TEST_DIR/app"
cp "$LAUNCHER" "$TEST_DIR/app/"
for v in 1.0.0 2.0.0; do
    printf 'fake jar\n' > "$TEST_DIR/app/qstatus-$v-jar-with-dependencies.jar"
done
out="$("$TEST_DIR/app/qstatus.sh" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$(cat "$MOCK_JAVA_LOG")" "qstatus-2.0.0-jar-with-dependencies.jar"

echo "ok: launcher.picks_latest"
