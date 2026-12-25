#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality start [OPTIONS]

Start stopped cquality container

  --id [ID]      Container id (container name: cquality-ID)
  --debug        Attach to the container with -ai
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

DEBUG=0
while [ $# -gt 0 ]; do
    case "$1" in
        --debug)
            DEBUG=1
            shift
            ;;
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
echo "Start $CONTAINER container..."
start_args=()
[ "$DEBUG" -eq 1 ] && start_args+=(-ai)
run docker start "${start_args[@]}" "$CONTAINER"
