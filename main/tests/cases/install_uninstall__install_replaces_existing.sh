#!/usr/bin/env bash
# Case:   install_uninstall.install_replaces_existing
# Command: ./install.sh
# Context: an installation already exists
# Expect:  announces replacement, removes old files, installs again
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
echo marker > "$HOME/.local/lib/cquality/marker"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "existing cquality installation found; replacing it"
assert_file_missing "$HOME/.local/lib/cquality/marker"
[ -x "$HOME/.local/bin/cquality" ] || fail "cquality should be reinstalled"

echo "ok: install_uninstall.install_replaces_existing"
