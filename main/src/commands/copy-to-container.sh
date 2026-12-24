#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

echo "Copy configs to container..."

for dir in conf extensions data; do
    echo "Copy config $dir to container..."
    verbose "copying $2/$1/$dir.tar.gz to $CONTAINER:/opt/sonarqube"
    run docker cp "$2/$1/$dir.tar.gz" "$CONTAINER:/opt/sonarqube"
done

verbose "copying $DOCKER_DIR/run.tar.gz to $CONTAINER:/opt/sonarqube"
run docker cp "$DOCKER_DIR/run.tar.gz" "$CONTAINER:/opt/sonarqube"
