#!/usr/bin/env bash
# Case:   install.adds_path_to_rc
# Command: ./install.sh
# Context: ~/.local/bin is not in PATH
# Expect:  adds the bin dir to ~/.bashrc
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
printf '# user rc\n' > "$HOME/.bashrc"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "not in PATH"
assert_contains "$out" "added $HOME/.local/bin to PATH in $HOME/.bashrc"
grep -qF "$HOME/.local/bin" "$HOME/.bashrc" || fail "PATH not added to .bashrc"

echo "ok: install.adds_path_to_rc"
