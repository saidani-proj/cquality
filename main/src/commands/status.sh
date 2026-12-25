#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality status [OPTIONS]

Show cquality container status

  --id [ID]      Container id (container name: cquality-ID)
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --verbose)
            export CQUALITY_VERBOSE=1
            shift
            ;;
        -h | --help)
            show_help
            exit 0
            ;;
        -*) die "unknown option '$1'" ;;
        *) die "unexpected argument '$1'" ;;
    esac
done

require_docker
if container_exists "$CONTAINER"; then
    state="$(docker inspect -f '{{.State.Status}}' "$CONTAINER")"
    echo "$CONTAINER: $state"
else
    echo "$CONTAINER: not found"
    exit 1
fi
