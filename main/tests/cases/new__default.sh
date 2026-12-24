#!/usr/bin/env bash
# Case:   new.default
# Command: cquality new ROOT_CONFIG --force
# Context: 
# Expect:  creates cquality with the default image and port, copies default conf/extensions/data and run.tar.gz into the container, starts it
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality"
assert_log_contains "docker rm -v cquality"
assert_log_contains "docker container create -it --name cquality -p 9000:9000"
assert_log_contains '--entrypoint bash sonarqube -c cd /opt/sonarqube && script=$(tar -xOf run.tar.gz run.sh) && eval "$script"'
assert_log_contains "docker cp $root/default/conf.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/default/extensions.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/default/data.tar.gz cquality:/opt/sonarqube"
assert_log_contains "/docker/run.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker start cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: new.default"
