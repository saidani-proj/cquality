#!/usr/bin/env bash
# Case:   new.named
# Command: cquality new ROOT_CONFIG hotspot --force
# Context: 
# Expect:  copies the hotspot configuration instead of default
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" hotspot
seed_container cquality stopped
out="$("$CQUALITY" new "$root" hotspot --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker cp $root/hotspot/conf.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/hotspot/extensions.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/hotspot/data.tar.gz cquality:/opt/sonarqube"
assert_log_not_contains "$root/default"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: new.named"
