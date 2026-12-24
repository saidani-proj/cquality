#!/usr/bin/env bash
# Case:   distribution.archive_layout
# Command: (see body)
# Context: 
# Expect:  bin/ contains the launcher and the jar, plus install.sh and uninstall.sh
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
archive="$(built_archive)"
for member in bin/qstatus.sh "bin/$JAR_NAME" install.sh uninstall.sh; do
    assert_archive_contains "$archive" "$member"
done
assert_archive_missing "$archive" "jar/"
assert_archive_missing "$archive" "jar/$JAR_NAME"
case "$(tar -tvzf "$archive" bin/qstatus.sh)" in
    *"-rwxr-xr-x"*) ;;
    *) fail "qstatus.sh should be executable in the archive" ;;
esac

echo "ok: distribution.archive_layout"
