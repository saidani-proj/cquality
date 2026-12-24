#!/usr/bin/env bash
# Case:   config_save.default
# Command: cquality config save ROOT_CONFIG
# Context: 
# Expect:  archives the container configuration into ROOT_CONFIG/default
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality stopped
seed_container_images
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
done
assert_log_contains "docker cp cquality:/opt/sonarqube/conf -"
[ -z "$(ls -A "$XDG_RUNTIME_DIR")" ] || fail "temporary save directory not removed"

echo "ok: config_save.default"
