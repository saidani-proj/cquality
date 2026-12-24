#!/usr/bin/env bash
# Case:   version.flag_short
# Command: cquality -v
# Context: 
# Expect:  "1.0.0", code 0
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" -v 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: version.flag_short"
