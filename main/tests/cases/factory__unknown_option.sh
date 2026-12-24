#!/usr/bin/env bash
# Case:   factory.unknown_option
# Command: cquality factory --bogus
# Context: 
# Expect:  "unknown option '--bogus'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --bogus 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "unknown option '--bogus'"

echo "ok: factory.unknown_option"
