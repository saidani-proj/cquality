#!/usr/bin/env bash
# Case:   runtime.flat_archive
# Command: (see body)
# Context: archives store files at their root instead of a top-level directory
# Expect:  files are copied into the target directories without nesting
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
mkdir -p "$runtime/bin"
printf '#!/bin/bash\necho FAKE_SONAR\n' > "$runtime/bin/run.sh"
chmod +x "$runtime/bin/run.sh"
src="$TEST_DIR/runtime-src"
for d in conf extensions data; do
    mkdir -p "$src/$d" "$runtime/$d"
    echo new > "$src/$d/new.txt"
    echo hidden > "$src/$d/.hidden"
    tar -czf "$runtime/$d.tar.gz" -C "$src/$d" .
    echo old > "$runtime/$d/old.txt"
done
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "FAKE_SONAR"
for d in conf extensions data; do
    assert_file_exists "$runtime/$d/new.txt"
    assert_file_exists "$runtime/$d/.hidden"
    assert_file_missing "$runtime/$d/old.txt"
    assert_file_missing "$runtime/$d/payload"
done
[ -z "$(find "$runtime" -maxdepth 1 -name '.conf*' -o -name '.extensions*' -o -name '.data*')" ] || fail "temporary directories not removed"

echo "ok: runtime.flat_archive"
