#!/usr/bin/env bash
# Case:   factory.image_option
# Command: cquality factory --image sonarqube:7.9-community
# Context: 
# Expect:  uses the requested SonarQube image through --image
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
out="$("$CQUALITY" factory --image sonarqube:7.9-community 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube:7.9-community"

echo "ok: factory.image_option"
