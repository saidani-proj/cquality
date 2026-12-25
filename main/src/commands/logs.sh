#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality logs [OPTIONS]

Show SonarQube logs

  --id [ID]      Container id (container name: cquality-ID)
  -f, --follow   Follow log output
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

FOLLOW=0
while [ $# -gt 0 ]; do
    case "$1" in
        -f | --follow)
            FOLLOW=1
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
require_container "$CONTAINER"
log_args=()
[ "$FOLLOW" -eq 1 ] && log_args+=(-f)
run docker logs "${log_args[@]}" "$CONTAINER"
