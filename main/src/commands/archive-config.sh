#!/usr/bin/env bash
set -euo pipefail

echo "Archive configuration..."

mkdir -p "$3/$1"
for dir in conf extensions data; do
    echo "Archive $dir..."
    if [ "$dir" = data ]; then
        # Never archive SonarQube runtime artifacts that are rebuilt at startup.
        tar -C "$2" --exclude='data/web' --exclude='data/es9' \
            -zcf "$3/$1/$dir.tar.gz" "$dir"
    else
        tar -C "$2" -zcf "$3/$1/$dir.tar.gz" "$dir"
    fi
done
