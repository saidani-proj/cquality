#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

echo "Copy configs from container..."

mkdir -p "$1"
# Stream each directory as a tar archive and extract it as the current host
# user. `docker cp` writes files with their container ownership and modes,
# which can leave them unreadable to non-root users on the host (for example
# conf/sonar.properties), making the subsequent archive step fail with
# "permission denied".
for dir in conf extensions data; do
    echo "Copy config $dir from container..."
    verbose "copying $CONTAINER:/opt/sonarqube/$dir to $1"
    if [ "$dir" = data ]; then
        # SonarQube rebuilds data/web (deployed plugins and web assets) and
        # data/es9 (Elasticsearch indices) at startup. They are not part of the
        # configuration and dominate the archive size, so skip them here.
        run docker cp "$CONTAINER:/opt/sonarqube/$dir" - |
            tar -C "$1" --exclude='data/web' --exclude='data/es9' -xf -
    else
        run docker cp "$CONTAINER:/opt/sonarqube/$dir" - |
            tar -C "$1" -xf -
    fi
done
chmod -R u+rwX "$1"
