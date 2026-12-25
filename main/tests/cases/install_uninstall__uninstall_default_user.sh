#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_default_user
# Command: ./uninstall.sh --force
# Context: 
# Expect:  removes the command, the uninstaller, ~/.local/lib/cquality and the container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed cquality from"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/bin/cquality-uninstall"
assert_file_missing "$HOME/.local/lib/cquality"

echo "ok: install_uninstall.uninstall_default_user"
