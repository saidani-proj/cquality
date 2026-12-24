#!/usr/bin/env bash
# Case:   uninstall.default_user
# Command: ./uninstall.sh
# Context: an installation exists
# Expect:  removes the commands and ~/.local/lib/qstatus
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$UNINSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed qstatus from"
assert_file_missing "$HOME/.local/bin/qstatus"
assert_file_missing "$HOME/.local/bin/qstatus-uninstall"
assert_file_missing "$HOME/.local/lib/qstatus"

echo "ok: uninstall.default_user"
