#!/usr/bin/env bash
# Case:   install.path_already_present
# Command: ./install.sh
# Context: ~/.local/bin is already in PATH
# Expect:  does not touch ~/.bashrc
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
export PATH="$HOME/.local/bin:$PATH"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
case "$out" in
    *"not in PATH"*) fail "should not warn when bin dir is already in PATH" ;;
esac
assert_file_missing "$HOME/.bashrc"

echo "ok: install.path_already_present"
