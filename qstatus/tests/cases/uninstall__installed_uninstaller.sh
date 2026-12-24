#!/usr/bin/env bash
# Case:   uninstall.installed_uninstaller
# Command: qstatus-uninstall
# Context: installed uninstaller is used
# Expect:  removes the installation
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/qstatus-uninstall" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed qstatus from"
assert_file_missing "$HOME/.local/bin/qstatus"
assert_file_missing "$HOME/.local/lib/qstatus"

echo "ok: uninstall.installed_uninstaller"
