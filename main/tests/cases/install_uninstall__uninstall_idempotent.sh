#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_idempotent
# Command: ./uninstall.sh --force
# Context: nothing is installed
# Expect:  "removed cquality from", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed cquality from"

echo "ok: install_uninstall.uninstall_idempotent"
