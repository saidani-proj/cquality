#!/usr/bin/env bash
# Case:   config_save.restricted_permissions
# Command: cquality config save ROOT_CONFIG
# Context: Container files have restrictive modes/ownership when streamed
# Expect:  archives extracted with readable permissions and no permission denied error
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
export MOCK_CP_TAR_MODE=000
seed_container cquality stopped
seed_container_images
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
[ "$code" -eq 0 ] || printf '%s\n' "$out" >&2
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
    tar -tzf "$root/default/$d.tar.gz" | grep -Fx "$d/content.txt" >/dev/null ||
        fail "$d archive should contain $d/content.txt"
done

echo "ok: config_save.restricted_permissions"
