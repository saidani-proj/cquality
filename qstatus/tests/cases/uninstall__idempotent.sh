#!/usr/bin/env bash
# Case:   uninstall.idempotent
# Command: ./uninstall.sh
# Context: nothing is installed
# Expect:  exits 0 and prints the removal message
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$UNINSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed qstatus from"

echo "ok: uninstall.idempotent"
