#!/usr/bin/env bash
# Case:   installed.version
# Command: qstatus --version
# Context: after ./install.sh
# Expect:  "1.0.0", code 0, jar resolved from lib/qstatus/bin
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
assert_contains "$(cat "$MOCK_JAVA_LOG")" "lib/qstatus/bin/$JAR_NAME"

echo "ok: installed.version"
