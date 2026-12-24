#!/usr/bin/env bash
# Case:   factory.option_equals
# Command: cquality factory --image=sonarqube:7.9-community --port=9100
# Context: 
# Expect:  accepts --option=value forms
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --image=sonarqube:7.9-community --port=9100 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9100:9000 sonarqube:7.9-community"

echo "ok: factory.option_equals"
