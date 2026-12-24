#!/usr/bin/env bash
# Case:   config_save.excludes_regenerable_data
# Command: cquality config save ROOT_CONFIG
# Context: Container data contains data/web and data/es9 runtime directories
# Expect:  data archive keeps the database and excludes data/web and data/es9
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
seed_container cquality stopped
seed_container_images
mkdir -p "$MOCK_CONTAINER_DIR/opt/sonarqube/data/web/deploy/plugins/java" \
    "$MOCK_CONTAINER_DIR/opt/sonarqube/data/es9/indices/abc"
printf 'plugin\n' > "$MOCK_CONTAINER_DIR/opt/sonarqube/data/web/deploy/plugins/java/plugin.jar"
printf 'index\n' > "$MOCK_CONTAINER_DIR/opt/sonarqube/data/es9/indices/abc/index"
printf 'database\n' > "$MOCK_CONTAINER_DIR/opt/sonarqube/data/sonar.mv.db"
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
listing="$(tar -tzf "$root/default/data.tar.gz")"
printf '%s\n' "$listing" | grep -Fx "data/content.txt" >/dev/null ||
    fail "data archive should contain data/content.txt"
printf '%s\n' "$listing" | grep -Fx "data/sonar.mv.db" >/dev/null ||
    fail "data archive should contain data/sonar.mv.db"
if printf '%s\n' "$listing" | grep -E '^data/(web|es9)(/|$)' >/dev/null; then
    fail "data archive should exclude data/web and data/es9"
fi

echo "ok: config_save.excludes_regenerable_data"
