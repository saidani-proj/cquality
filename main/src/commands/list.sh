#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality list [OPTIONS]

List available cquality containers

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
names="$(docker ps -a --format '{{.Names}}')"
found=0
if [ -n "$names" ]; then
    while IFS= read -r name; do
        case "$name" in
            cquality | cquality-*)
                echo "$name"
                found=1
                ;;
        esac
    done <<<"$names"
fi
if [ "$found" -eq 0 ]; then
    echo "no containers found"
fi
