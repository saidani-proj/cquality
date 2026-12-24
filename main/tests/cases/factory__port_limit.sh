#!/usr/bin/env bash
# Case:   factory.port_limit
# Command: cquality factory --port 9100 --limit 850m
# Context: 
# Expect:  -p 9100:9000 and -m 850m present
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --port 9100 --limit 850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9100:9000 -m 850m sonarqube"

echo "ok: factory.port_limit"
