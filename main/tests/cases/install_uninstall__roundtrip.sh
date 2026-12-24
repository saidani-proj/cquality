#!/usr/bin/env bash
# Case:   install_uninstall.roundtrip
# Command: (see body)
# Context: 
# Expect:  install then uninstall leaves no trace, unrelated files preserved
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
echo keep > "$HOME/.local/bin/keep-me"
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/bin/cquality-uninstall"
assert_file_missing "$HOME/.local/lib/cquality"
assert_file_exists "$HOME/.local/bin/keep-me"

echo "ok: install_uninstall.roundtrip"
