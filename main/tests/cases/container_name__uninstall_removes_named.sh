#!/usr/bin/env bash
# Case:   container_name.uninstall_removes_named
# Command: (see body)
# Context: a named container exists and the uninstaller runs without --keep-data
# Expect:  removes the named container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
seed_container demo running
out="$("$UNINSTALL_SH" --force --name demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed container demo"
assert_file_missing "$HOME/.local/bin/cquality"
grep -q '^demo:' "$MOCK_STATE" && fail "named container should be removed"

echo "ok: container_name.uninstall_removes_named"
