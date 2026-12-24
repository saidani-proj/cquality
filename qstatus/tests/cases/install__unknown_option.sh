#!/usr/bin/env bash
# Case:   install.unknown_option
# Command: ./install.sh --bogus
# Context: 
# Expect:  "unknown option", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$INSTALL_SH" --bogus 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "unknown option"

echo "ok: install.unknown_option"
