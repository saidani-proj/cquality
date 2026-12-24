#!/usr/bin/env bash
# Case:   config_save.missing_root
# Command: cquality config save
# Context: 
# Expect:  "ROOT_CONFIG must be specified", code 1
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" config save 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "ROOT_CONFIG must be specified"

echo "ok: config_save.missing_root"
