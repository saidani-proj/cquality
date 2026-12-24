#!/usr/bin/env bash
# Case:   factory.replaces_existing
# Command: (see body)
# Context: a cquality container already exists
# Expect:  stops and removes it before docker run
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality running
out="$("$CQUALITY" factory --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality"
assert_log_contains "docker rm -v cquality"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: factory.replaces_existing"
