#!/usr/bin/env bash
# Case:   install_uninstall.installed_version
# Command: (see body)
# Context: 
# Expect:  installed copy of cquality runs --version
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: install_uninstall.installed_version"
