#!/usr/bin/env bash
# Case:   build.replaces_old_version
# Command: ./build.sh
# Context: an older jar is already staged
# Expect:  the old jar is removed, only one jar remains
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
printf 'old\n' > "$STAGED_PROJECT/src/qstatus-0.9.0-jar-with-dependencies.jar"
build_src_copy >/dev/null 2>&1 || fail "src build failed"
assert_file_missing "$STAGED_PROJECT/src/qstatus-0.9.0-jar-with-dependencies.jar"
assert_file_exists "$STAGED_PROJECT/src/$JAR_NAME"
assert_eq "$(find "$STAGED_PROJECT/src" -maxdepth 1 -name 'qstatus-*-jar-with-dependencies.jar' | wc -l)" "1" "single jar"

echo "ok: build.replaces_old_version"
