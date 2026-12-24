#!/usr/bin/env bash
# Case:   new.missing_root
# Command: cquality new
# Context: 
# Expect:  "ROOT_CONFIG must be specified", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" new 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "ROOT_CONFIG must be specified"

echo "ok: new.missing_root"
