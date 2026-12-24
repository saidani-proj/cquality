#!/usr/bin/env bash
# Case:   install_uninstall.install_bin_not_writable
# Command: ./install.sh
# Context: bin_dir not writable
# Expect:  clear error message, code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
mkdir -p "$HOME/.local/bin"
chmod 555 "$HOME/.local/bin"
if [ "$(id -u)" = "0" ]; then skip "root bypasses permission bits"; fi
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "is not writable"
[ ! -e "$HOME/.local/lib/cquality" ] || fail "nothing should be installed"

echo "ok: install_uninstall.install_bin_not_writable"
