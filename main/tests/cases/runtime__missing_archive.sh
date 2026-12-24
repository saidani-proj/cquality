#!/usr/bin/env bash
# Case:   runtime.missing_archive
# Command: (see body)
# Context: conf.tar.gz is missing
# Expect:  refuses to run and keeps the existing conf directory
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
mkdir -p "$runtime/conf" "$runtime/extensions" "$runtime/data" "$runtime/bin"
echo old > "$runtime/conf/old.txt"
printf '#!/bin/bash\necho FAKE_SONAR\n' > "$runtime/bin/run.sh"
chmod +x "$runtime/bin/run.sh"
for d in extensions data; do
    tar -czf "$runtime/$d.tar.gz" -C "$runtime" "$d"
done
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "missing conf.tar.gz"
assert_file_exists "$runtime/conf/old.txt"

echo "ok: runtime.missing_archive"
