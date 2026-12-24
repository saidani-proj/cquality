#!/usr/bin/env bash
# Case:   install_uninstall.install_help
# Command: ./install.sh --help
# Context: 
# Expect:  "Usage: ./install.sh", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$INSTALL_SH" --help 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Usage: ./install.sh"
assert_contains "$out" "Usage"

echo "ok: install_uninstall.install_help"
