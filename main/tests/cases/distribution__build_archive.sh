#!/usr/bin/env bash
# Case:   distribution.build_archive
# Command: ./dist/build.sh
# Context: 
# Expect:  builds cquality-1.0.0.tar.gz and the installers
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
out="$(build_project_copy 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
archive="$(built_archive)"
[ -n "$archive" ] || fail "no archive was built"
assert_eq "$(basename "$archive")" "cquality-1.0.0.tar.gz" "archive name"
versioned_installer="${archive%.tar.gz}-install.sh"
[ -x "$versioned_installer" ] || fail "versioned installer should be executable"
latest_installer="$STAGED_PROJECT/dist/cquality-install.sh"
[ -x "$latest_installer" ] || fail "versionless installer should be executable"
cmp "$versioned_installer" "$latest_installer" || fail "versionless installer should match the versioned one"
assert_contains "$out" "built "

echo "ok: distribution.build_archive"
