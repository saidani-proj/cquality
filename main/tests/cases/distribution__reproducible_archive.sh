#!/usr/bin/env bash
# Case:   distribution.reproducible_archive
# Command: (see body)
# Context: 
# Expect:  two consecutive builds produce the same archive checksum
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
sum1="$(sha256sum "$archive" | cut -d' ' -f1)"
build_project_copy >/dev/null
archive="$(built_archive)"
sum2="$(sha256sum "$archive" | cut -d' ' -f1)"
assert_eq "$sum1" "$sum2" "archive checksum"

echo "ok: distribution.reproducible_archive"
