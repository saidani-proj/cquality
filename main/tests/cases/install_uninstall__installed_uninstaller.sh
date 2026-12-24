#!/usr/bin/env bash
# Case:   install_uninstall.installed_uninstaller
# Command: (see body)
# Context: 
# Expect:  installed cquality-uninstall removes the installation
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
[ -L "$HOME/.local/bin/cquality-uninstall" ] || fail "uninstaller should be a symlink"
[ -x "$HOME/.local/lib/cquality/bin/cquality-uninstall.sh" ] || fail "uninstaller payload not installed"
help_out="$("$HOME/.local/bin/cquality-uninstall" --help 2>&1)"
assert_contains "$help_out" "Usage: cquality-uninstall"
out="$("$HOME/.local/bin/cquality-uninstall" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed cquality from"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/lib/cquality"

echo "ok: install_uninstall.installed_uninstaller"
