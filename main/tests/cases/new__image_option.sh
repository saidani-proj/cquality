#!/usr/bin/env bash
# Case:   new.image_option
# Command: cquality new ROOT_CONFIG --image sonarqube:7.9-community
# Context: 
# Expect:  uses the requested SonarQube image through --image
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --image sonarqube:7.9-community 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "--entrypoint bash sonarqube:7.9-community -c"

echo "ok: new.image_option"
