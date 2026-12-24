#!/usr/bin/env bash
# Case:   distribution.build_archive
# Command: ./dist/build.sh
# Context: 
# Expect:  builds qstatus-1.0.0.tar.gz and the installers
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
out="$(build_dist_copy 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
archive="$(built_archive)"
[ -n "$archive" ] || fail "no archive was built"
assert_eq "$(basename "$archive")" "qstatus-1.0.0.tar.gz" "archive name"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "installer should be executable"
latest_installer="$STAGED_PROJECT/dist/qstatus-install.sh"
[ -x "$latest_installer" ] || fail "versionless installer should be executable"
cmp "$installer" "$latest_installer" || fail "versionless installer should match the versioned one"
assert_contains "$out" "built "

echo "ok: distribution.build_archive"
