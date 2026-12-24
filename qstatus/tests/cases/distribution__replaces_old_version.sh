#!/usr/bin/env bash
# Case:   distribution.replaces_old_version
# Command: ./dist/build.sh
# Context: an older archive and installer are present
# Expect:  the old version is removed, only one version remains
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
printf 'old\n' > "$STAGED_PROJECT/dist/qstatus-0.9.0.tar.gz"
printf 'old\n' > "$STAGED_PROJECT/dist/qstatus-0.9.0-install.sh"
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
assert_file_missing "$STAGED_PROJECT/dist/qstatus-0.9.0.tar.gz"
assert_file_missing "$STAGED_PROJECT/dist/qstatus-0.9.0-install.sh"
assert_eq "$(find "$STAGED_PROJECT/dist" -maxdepth 1 -name 'qstatus-*.tar.gz' | wc -l)" "1" "single archive"
assert_eq "$(find "$STAGED_PROJECT/dist" -maxdepth 1 -name 'qstatus-*-install.sh' | wc -l)" "1" "single installer"

echo "ok: distribution.replaces_old_version"
