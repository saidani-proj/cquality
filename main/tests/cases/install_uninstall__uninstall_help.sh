#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_help
# Command: ./uninstall.sh --help
# Context: 
# Expect:  "Usage: ./uninstall.sh", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$UNINSTALL_SH" --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage: ./uninstall.sh"
assert_contains "$out" "Usage"

echo "ok: install_uninstall.uninstall_help"
