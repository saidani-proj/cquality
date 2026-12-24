#!/usr/bin/env bash
# Case:   build.calls_maven
# Command: ./build.sh
# Context: 
# Expect:  app/mvnw is called with -DskipTests package
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_src_copy >/dev/null 2>&1 || fail "src build failed"
log="$(cat "$MOCK_MVN_LOG")"
assert_contains "$log" "mvnw -f $STAGED_PROJECT/app/pom.xml"
assert_contains "$log" "-DskipTests"
assert_contains "$log" "package"

echo "ok: build.calls_maven"
