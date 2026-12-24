#!/usr/bin/env bash
# Case:   distribution.piped_install
# Command: (see body)
# Context: 
# Expect:  the installer piped to bash downloads the release archive and installs cquality
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
if ! command -v curl > /dev/null 2>&1; then skip "curl not available"; fi
out="$(cat "$installer" | CQUALITY_RELEASE_BASE_URL="file://$STAGED_PROJECT/dist" bash 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed cquality to"
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"

echo "ok: distribution.piped_install"
