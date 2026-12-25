#!/usr/bin/env bash
# Case:   container_id.config
# Command: (see body)
# Context: the cquality-ID container exists
# Expect:  config save uses the cquality-ID container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality-demo stopped
seed_container_images
out="$("$CQUALITY" --id demo config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker cp cquality-demo:/opt/sonarqube/conf -"
assert_log_contains "docker cp cquality-demo:/opt/sonarqube/extensions -"
assert_log_contains "docker cp cquality-demo:/opt/sonarqube/data -"
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
done
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "container 'cquality' does not exist"

echo "ok: container_id.config"
