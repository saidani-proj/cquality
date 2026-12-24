#!/usr/bin/env bash
# Case:   distribution.archive_layout
# Command: (see body)
# Context: 
# Expect:  archive contains bin/ (including the uninstaller payload), commands/, docker/, VERSION, install.sh and uninstall.sh with executable bits
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
for member in \
    bin/cquality.sh bin/cquality-uninstall.sh bin/common.sh bin/config.sh \
    commands/start-new.sh commands/start-factory.sh commands/start.sh \
    commands/stop.sh commands/copy-to-container.sh commands/copy-from-container.sh \
    commands/archive-config.sh \
    commands/config.sh commands/config-save.sh commands/config-load.sh \
    commands/config-list.sh commands/config-remove.sh \
    commands/restart.sh commands/status.sh commands/logs.sh \
    docker/run.tar.gz VERSION install.sh uninstall.sh; do
    assert_archive_contains "$archive" "$member"
done
assert_file_exists "$STAGED_PROJECT/dist/SHA256SUMS"
case "$(tar -tvzf "$archive" bin/cquality.sh)" in
    *"-rwxr-xr-x"*) ;;
    *) fail "cquality.sh should be executable in the archive" ;;
esac

echo "ok: distribution.archive_layout"
