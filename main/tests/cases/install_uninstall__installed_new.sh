#!/usr/bin/env bash
# Case:   install_uninstall.installed_new
# Command: (see body)
# Context: 
# Expect:  installed copy resolves docker/run.tar.gz and starts the container
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$HOME/.local/bin/cquality" new "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker cp $HOME/.local/lib/cquality/docker/run.tar.gz cquality:/opt/sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: install_uninstall.installed_new"
