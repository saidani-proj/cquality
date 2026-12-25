#!/usr/bin/env bash
# Case:   list.containers
# Command: (see body)
# Context: cquality, cquality-demo and an unrelated container exist
# Expect:  lists cquality and cquality-demo but not unrelated containers
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
seed_container cquality-demo stopped
seed_container unrelated running
out="$("$CQUALITY" list 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "cquality"
assert_contains "$out" "cquality-demo"
case "$out" in
    *unrelated*) fail "list should not include unrelated containers" ;;
esac

echo "ok: list.containers"
