#!/usr/bin/env bash
# Case:   config_save.create_root
# Command: cquality config save ROOT_CONFIG
# Context: ROOT_CONFIG does not exist
# Expect:  creates ROOT_CONFIG and archives the configuration into ROOT_CONFIG/default
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality stopped
seed_container_images
root="$TEST_DIR/images/new-configs"
[ ! -e "$root" ] || fail "test root should start absent"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
[ -d "$root" ] || fail "ROOT_CONFIG should be created"
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
done

echo "ok: config_save.create_root"
