#!/usr/bin/env bash
set -euo pipefail

echo "Archive run..."

docker_dir="$(cd "$(dirname "$0")" && pwd)"
tar --sort=name --mtime='UTC 2020-01-01' --owner=0 --group=0 --numeric-owner \
    -C "$docker_dir" -cf - run.sh | gzip -9n >"$docker_dir/run.tar.gz"
