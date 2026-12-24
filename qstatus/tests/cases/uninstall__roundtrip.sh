#!/usr/bin/env bash
# Case:   uninstall.roundtrip
# Command: ./uninstall.sh
# Context: other files exist in ~/.local/bin
# Expect:  only qstatus files are removed
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
echo keep > "$HOME/.local/bin/keep-me"
out="$("$UNINSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_file_missing "$HOME/.local/bin/qstatus"
assert_file_missing "$HOME/.local/bin/qstatus-uninstall"
assert_file_missing "$HOME/.local/lib/qstatus"
assert_file_exists "$HOME/.local/bin/keep-me"

echo "ok: uninstall.roundtrip"
