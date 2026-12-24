#!/usr/bin/env bash
# Case:   install_uninstall.install_path_already_present
# Command: ./install.sh
# Context: bin_dir already in PATH
# Expect:  no PATH warning, no rc change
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

echo "ok: install_uninstall.install_path_already_present"
