#!/usr/bin/env bash
# Case:   runtime.read_only_image
# Command: (see body)
# Context: the image directory and conf are read-only and bin/run.sh is absent
# Expect:  restores the archives and delegates to docker/entrypoint.sh
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
src="$TEST_DIR/runtime-src"
for d in conf extensions data; do
    mkdir -p "$src/$d" "$runtime/$d"
    echo new > "$src/$d/new.txt"
    echo hidden > "$src/$d/.hidden"
    tar -czf "$runtime/$d.tar.gz" -C "$src" "$d"
    echo old > "$runtime/$d/old.txt"
    echo oldhidden > "$runtime/$d/.oldhidden"
    chmod 550 "$runtime/$d"
done
mkdir -p "$runtime/docker"
printf '#!/bin/bash\necho FAKE_ENTRYPOINT\n' > "$runtime/docker/entrypoint.sh"
chmod +x "$runtime/docker/entrypoint.sh"
chmod 550 "$runtime"
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "FAKE_ENTRYPOINT"
for d in conf extensions data; do
    assert_file_exists "$runtime/$d/new.txt"
    assert_file_exists "$runtime/$d/.hidden"
    assert_file_missing "$runtime/$d/old.txt"
    assert_file_missing "$runtime/$d/.oldhidden"
done

echo "ok: runtime.read_only_image"
