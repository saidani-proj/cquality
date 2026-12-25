#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality restart [OPTIONS]

Restart cquality container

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
echo "Restart $CONTAINER container..."
run docker restart "$CONTAINER"
