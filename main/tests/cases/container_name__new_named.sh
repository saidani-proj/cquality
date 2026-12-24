#!/usr/bin/env bash
# Case:   container_name.new_named
# Command: (see body)
# Context: --name is passed after the command
# Expect:  creates and starts the named container with copied configs
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
seed_container demo stopped
out="$("$CQUALITY" new "$root" --name demo --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop demo"
assert_log_contains "docker rm -v demo"
assert_log_not_contains "docker stop cquality"
assert_log_contains "docker container create -it --name demo -p 9000:9000"
assert_log_contains "docker cp $root/default/conf.tar.gz demo:/opt/sonarqube"
assert_log_contains "docker cp $root/default/extensions.tar.gz demo:/opt/sonarqube"
assert_log_contains "docker cp $root/default/data.tar.gz demo:/opt/sonarqube"
assert_log_contains "/docker/run.tar.gz demo:/opt/sonarqube"
assert_log_contains "docker start demo"
grep -q '^demo:running' "$MOCK_STATE" || fail "named container not running"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"

echo "ok: container_name.new_named"
