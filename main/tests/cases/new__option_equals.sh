#!/usr/bin/env bash
# Case:   new.option_equals
# Command: cquality new ROOT_CONFIG --image=sonarqube:7.9-community --port=9100 --limit=850m
# Context: 
# Expect:  accepts --option=value forms
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --image=sonarqube:7.9-community --port=9100 --limit=850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "--entrypoint bash sonarqube:7.9-community -c"
assert_log_contains "-p 9100:9000"
assert_log_contains "-m 850m"

echo "ok: new.option_equals"
