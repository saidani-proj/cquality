#!/usr/bin/env bash
# Case:   install_uninstall.install_zsh_rc
# Command: ./install.sh
# Context: SHELL is zsh and ~/.zshrc is missing
# Expect:  ~/.zshrc created with the PATH line
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
export SHELL=/usr/bin/zsh
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_file_exists "$HOME/.zshrc"
grep -qF "$HOME/.local/bin" "$HOME/.zshrc" || fail "PATH not added to .zshrc"

echo "ok: install_uninstall.install_zsh_rc"
