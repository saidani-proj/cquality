#!/usr/bin/env bash
# Case:   config_load.default
# Command: cquality config load ROOT_CONFIG
# Context: 
# Expect:  copies ROOT_CONFIG/default archives into the container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
out="$("$CQUALITY" config load "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
for d in conf extensions data; do
    assert_log_contains "docker cp $root/default/$d.tar.gz cquality:/opt/sonarqube"
    assert_file_exists "$MOCK_CONTAINER_DIR/opt/sonarqube/$d.tar.gz"
done
assert_file_exists "$MOCK_CONTAINER_DIR/opt/sonarqube/run.tar.gz"

echo "ok: config_load.default"
