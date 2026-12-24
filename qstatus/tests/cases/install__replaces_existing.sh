#!/usr/bin/env bash
# Case:   install.replaces_existing
# Command: ./install.sh
# Context: an installation already exists
# Expect:  removes the previous installation, reinstalls
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
echo marker > "$HOME/.local/lib/qstatus/marker"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "existing qstatus installation found; replacing it"
assert_file_missing "$HOME/.local/lib/qstatus/marker"
[ -x "$HOME/.local/bin/qstatus" ] || fail "qstatus should be reinstalled"

echo "ok: install.replaces_existing"
