#!/usr/bin/env bash
# Case:   distribution.piped_install
# Command: (see body)
# Context: the installer is piped to bash, as with curl
# Expect:  downloads the release archive from a base URL, installs and --version works
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
installer="$STAGED_PROJECT/dist/qstatus-1.0.0-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
if ! command -v curl > /dev/null 2>&1; then skip "curl not available"; fi
out="$(cat "$installer" | QSTATUS_RELEASE_BASE_URL="file://$STAGED_PROJECT/dist" bash 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_file_exists "$HOME/.local/lib/qstatus/bin/$JAR_NAME"
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: distribution.piped_install"
