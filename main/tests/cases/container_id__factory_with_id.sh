#!/usr/bin/env bash
# Case:   container_id.factory_with_id
# Command: (see body)
# Context: --id is passed before the command
# Expect:  creates the cquality-ID container through docker run
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" --id demo factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality-demo -d -p 9000:9000 sonarqube"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"
grep -q '^cquality:' "$MOCK_STATE" && fail "default container should not be created"

echo "ok: container_id.factory_with_id"
