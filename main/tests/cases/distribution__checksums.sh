#!/usr/bin/env bash
# Case:   distribution.checksums
# Command: (see body)
# Context: 
# Expect:  SHA256SUMS is generated and verifies the archive and installer
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
stage_project_copy
build_project_copy >/dev/null
assert_file_exists "$STAGED_PROJECT/dist/SHA256SUMS"
( cd "$STAGED_PROJECT/dist" && sha256sum -c SHA256SUMS >/dev/null )

echo "ok: distribution.checksums"
