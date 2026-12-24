#!/usr/bin/env bash
# Case:   new.unknown_option
# Command: cquality new ROOT_CONFIG --bogus
# Context: 
# Expect:  "unknown option '--bogus'", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" new ROOT_CONFIG --bogus 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "unknown option '--bogus'"

echo "ok: new.unknown_option"
