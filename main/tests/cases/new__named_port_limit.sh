#!/usr/bin/env bash
# Case:   new.named_port_limit
# Command: cquality new ROOT_CONFIG hotspot --port 9100 --limit 850m
# Context: 
# Expect:  named configuration with custom port and memory limit
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" hotspot
out="$("$CQUALITY" new "$root" hotspot --port 9100 --limit 850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "-p 9100:9000"
assert_log_contains "-m 850m"
assert_log_contains "docker cp $root/hotspot/conf.tar.gz cquality:/opt/sonarqube"

echo "ok: new.named_port_limit"
