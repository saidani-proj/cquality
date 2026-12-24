#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_dry_run
# Command: ./uninstall.sh --dry-run
# Context: an installation exists
# Expect:  prints would remove, leaves the installation in place
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$UNINSTALL_SH" --dry-run 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "would remove"
assert_file_exists "$HOME/.local/bin/cquality"
assert_file_exists "$HOME/.local/lib/cquality"

echo "ok: install_uninstall.uninstall_dry_run"
