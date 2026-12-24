#!/usr/bin/env bash
# Case:   install_uninstall.install_default_user
# Command: ./install.sh
# Context: 
# Expect:  command symlink in ~/.local/bin, files in ~/.local/lib/cquality, executable modes
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
[ -L "$HOME/.local/bin/cquality" ] || fail "cquality should be a symlink on PATH"
[ -x "$HOME/.local/lib/cquality/bin/cquality.sh" ] || fail "cquality.sh not installed"
[ -x "$HOME/.local/lib/cquality/bin/cquality-uninstall.sh" ] || fail "uninstaller payload not installed"
[ -d "$HOME/.local/lib/cquality/commands" ] || fail "commands not installed"
[ -f "$HOME/.local/lib/cquality/docker/run.tar.gz" ] || fail "docker/run.tar.gz not installed"
[ -f "$HOME/.local/lib/cquality/VERSION" ] || fail "VERSION not installed"
[ -L "$HOME/.local/bin/cquality-uninstall" ] || fail "uninstaller should be a symlink"
assert_contains "$out" "installed cquality to"
assert_contains "$out" "installed uninstaller to"
assert_eq "$(stat -c %a "$HOME/.local/lib/cquality/bin/cquality.sh")" "755" "command mode"
assert_eq "$(stat -c %a "$HOME/.local/lib/cquality/commands/start.sh")" "755" "command script mode"

echo "ok: install_uninstall.install_default_user"
