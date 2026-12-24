#!/usr/bin/env bash
# Case:   build.builds_jar
# Command: ./build.sh
# Context: 
# Expect:  jar copied to src/, "built " printed
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
out="$(build_src_copy 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "built "
assert_file_exists "$STAGED_PROJECT/src/$JAR_NAME"
assert_eq "$(find "$STAGED_PROJECT/src" -maxdepth 1 -name 'qstatus-*-jar-with-dependencies.jar' | wc -l)" "1" "single jar"

echo "ok: build.builds_jar"
