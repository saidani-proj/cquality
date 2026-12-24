#!/usr/bin/env bash
# Case:   new.replaces_existing
# Command: (see body)
# Context: a cquality container already exists
# Expect:  stops, removes then creates the container in that order
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality running
out="$("$CQUALITY" new "$root" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
stop_line=$(grep -n 'docker stop cquality' "$MOCK_DOCKER_LOG" | head -1 | cut -d: -f1)
rm_line=$(grep -n 'docker rm -v cquality' "$MOCK_DOCKER_LOG" | head -1 | cut -d: -f1)
create_line=$(grep -n 'docker container create' "$MOCK_DOCKER_LOG" | head -1 | cut -d: -f1)
[ "$stop_line" -lt "$rm_line" ] || fail "stop must happen before rm"
[ "$rm_line" -lt "$create_line" ] || fail "rm must happen before create"
assert_eq "$(grep -c '^cquality:' "$MOCK_STATE")" "1" "single container state"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: new.replaces_existing"
