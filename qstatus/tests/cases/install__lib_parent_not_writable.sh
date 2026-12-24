#!/usr/bin/env bash
# Case:   install.lib_parent_not_writable
# Command: ./install.sh
# Context: ~/.local/lib is read-only
# Expect:  "is not writable", code 1, nothing installed
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
mkdir -p "$HOME/.local/lib"
chmod 555 "$HOME/.local/lib"
if [ "$(id -u)" = "0" ]; then skip "root bypasses permission bits"; fi
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "is not writable"
[ ! -e "$HOME/.local/lib/qstatus" ] || fail "nothing should be installed"

echo "ok: install.lib_parent_not_writable"
