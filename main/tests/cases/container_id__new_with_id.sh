#!/usr/bin/env bash
# Case:   container_id.new_with_id
# Command: (see body)
# Context: --id is passed after the command
# Expect:  creates and starts the cquality-ID container with copied configs
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
seed_container cquality-demo stopped
out="$("$CQUALITY" new "$root" --id demo --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality-demo"
assert_log_contains "docker rm -v cquality-demo"
grep -qx 'docker stop cquality' "$MOCK_DOCKER_LOG" && fail "default container should be untouched"
assert_log_contains "docker container create -it --name cquality-demo -p 9000:9000"
assert_log_contains "docker cp $root/default/conf.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "docker cp $root/default/extensions.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "docker cp $root/default/data.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "/docker/run.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "docker start cquality-demo"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"

echo "ok: container_id.new_with_id"
