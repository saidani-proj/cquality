#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_keep_data
# Command: ./uninstall.sh --keep-data --force
# Context: an installation and a container exist
# Expect:  removes the installation and keeps the container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality running
out="$("$UNINSTALL_SH" --keep-data --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "kept container cquality"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/lib/cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container should be kept"

echo "ok: install_uninstall.uninstall_keep_data"
