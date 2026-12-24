#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_removes_container
# Command: ./uninstall.sh --force
# Context: an installation and a container exist
# Expect:  removes the installation and the container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality running
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed container cquality"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/lib/cquality"
grep -q '^cquality:' "$MOCK_STATE" && fail "container should be removed"

echo "ok: install_uninstall.uninstall_removes_container"
