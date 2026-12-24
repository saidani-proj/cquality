#!/usr/bin/env bash
# Case:   install.default_user
# Command: ./install.sh
# Context: 
# Expect:  installs launcher and jar in ~/.local/lib/qstatus/bin, symlink in ~/.local/bin
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_contains "$out" "installed uninstaller to"
[ -L "$HOME/.local/bin/qstatus" ] || fail "qstatus should be a symlink on PATH"
[ -x "$HOME/.local/bin/qstatus-uninstall" ] || fail "uninstaller not installed"
[ -f "$HOME/.local/lib/qstatus/bin/qstatus.sh" ] || fail "launcher not installed"
[ -f "$HOME/.local/lib/qstatus/bin/$JAR_NAME" ] || fail "jar not installed in bin/"
[ ! -e "$HOME/.local/lib/qstatus/jar" ] || fail "jar must not live in a jar/ folder"
assert_eq "$(stat -c %a "$HOME/.local/lib/qstatus/bin/qstatus.sh")" "755" "launcher mode"

echo "ok: install.default_user"
