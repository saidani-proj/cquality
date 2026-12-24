#!/usr/bin/env bash
# Case:   runtime.replaces_hidden_files
# Command: (see body)
# Context: archives are valid
# Expect:  replaces the target directories and removes hidden files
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
    tar -czf "$runtime/$d.tar.gz" -C "$src" "$d"
    echo old > "$runtime/$d/old.txt"
    echo oldhidden > "$runtime/$d/.oldhidden"
done
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "FAKE_SONAR"
for d in conf extensions data; do
    assert_file_exists "$runtime/$d/new.txt"
    assert_file_exists "$runtime/$d/.hidden"
    assert_file_missing "$runtime/$d/old.txt"
    assert_file_missing "$runtime/$d/.oldhidden"
done

echo "ok: runtime.replaces_hidden_files"
