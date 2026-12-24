#!/usr/bin/env bash
# Case:   install_uninstall.uninstall_system_requires_root
# Command: ./uninstall.sh --system
# Context: non-root user
# Expect:  "requires root", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
if [ "$(id -u)" = "0" ]; then skip "already root"; fi
out="$("$UNINSTALL_SH" --system 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "requires root"

echo "ok: install_uninstall.uninstall_system_requires_root"
