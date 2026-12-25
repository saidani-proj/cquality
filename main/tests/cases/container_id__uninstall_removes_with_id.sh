#!/usr/bin/env bash
# Case:   container_id.uninstall_removes_with_id
# Command: (see body)
# Context: a cquality-ID container exists and the uninstaller runs with --id
# Expect:  removes the cquality-ID container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality-demo running
out="$("$UNINSTALL_SH" --force --id demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed container cquality-demo"
assert_file_missing "$HOME/.local/bin/cquality"
grep -q '^cquality-demo:' "$MOCK_STATE" && fail "identified container should be removed"

echo "ok: container_id.uninstall_removes_with_id"
