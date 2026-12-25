#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality factory [OPTIONS]

Start new cquality container using factory configuration

  --id [ID]      Container id (container name: cquality-ID)
  --image [N]    SonarQube image name (default: sonarqube)
  --port [P]     Exposed port (default: 9000)
  --limit [L]    Memory limit (example: 850m)
  --debug        Run attached without -d
  --force, --yes Replace an existing container without confirmation
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

IMAGE="sonarqube"
PORT=9000
LIMIT=""
DEBUG=0
FORCE=0

while [ $# -gt 0 ]; do
    case "$1" in
        --image)
            require_value "$1" "${2:-}"
            IMAGE="$2"
            shift 2
            ;;
        --image=*)
            IMAGE="${1#*=}"
            [ -n "$IMAGE" ] || die "option '${1%%=*}' requires a value"
            shift
            ;;
        --port)
            require_value "$1" "${2:-}"
            PORT="$2"
            shift 2
            ;;
        --port=*)
            PORT="${1#*=}"
            [ -n "$PORT" ] || die "option '--port' requires a value"
            shift
            ;;
        --limit)
            require_value "$1" "${2:-}"
            LIMIT="$2"
            shift 2
            ;;
        --limit=*)
            LIMIT="${1#*=}"
            [ -n "$LIMIT" ] || die "option '--limit' requires a value"
            shift
            ;;
        --debug)
            DEBUG=1
            shift
            ;;
        --force | --yes)
            FORCE=1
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
        --)
            shift
            [ $# -eq 0 ] || die "unexpected argument '$1'"
            ;;
        -*) die "unknown option '$1'" ;;
        *) die "unexpected argument '$1'" ;;
    esac
done

validate_port "$PORT"
require_docker
confirm_replace "$FORCE"

verbose "starting factory container '$CONTAINER' from image '$IMAGE' on port $PORT"
if container_exists "$CONTAINER"; then
    run docker stop "$CONTAINER" >/dev/null || true
    run docker rm -v "$CONTAINER" >/dev/null || true
fi

run_args=(--name "$CONTAINER")
[ "$DEBUG" -eq 1 ] || run_args+=(-d)
run_args+=(-p "$PORT:9000")
[ -n "$LIMIT" ] && run_args+=(-m "$LIMIT")
run_args+=("$IMAGE")
run docker run "${run_args[@]}"
