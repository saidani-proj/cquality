#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_no_force_aborts
# Command: ./uninstall.sh
# Context: non-interactive shell and no --force
# Expect:  refuses to remove without --force, installation and container preserved
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality running
out="$("$UNINSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "without --force"
assert_file_exists "$HOME/.local/bin/cquality"
assert_file_exists "$HOME/.local/lib/cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container should be untouched"

echo "ok: install_uninstall.uninstall_no_force_aborts"
