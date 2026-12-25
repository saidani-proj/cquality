#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"
# shellcheck source=../bin/config.sh
source "$(dirname "$0")/../bin/config.sh"

show_help() {
    cat <<'EOF'
Usage : cquality new ROOT_CONFIG [CONFIG_NAME] [OPTIONS]

Start new cquality container using custom configuration

  ROOT_CONFIG    Directory containing configurations
  CONFIG_NAME    Configuration name, a directory with the same name must exist
                 in ROOT_CONFIG. Takes 'default' when not specified.

  --id [ID]      Container id (container name: cquality-ID)
  --image [N]    SonarQube image name (default: sonarqube)
  --port [P]     Exposed port (default: 9000)
  --limit [L]    Memory limit (example: 850m)
  --debug        Run attached with -ai
  --force, --yes Replace an existing container without confirmation
  --no-verify    Skip ROOT_CONFIG/CONFIG_NAME archive validation
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

IMAGE="sonarqube"
PORT=9000
LIMIT=""
DEBUG=0
FORCE=0
NO_VERIFY=0
POSITIONAL=()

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
        --no-verify)
            NO_VERIFY=1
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
            while [ $# -gt 0 ]; do
                POSITIONAL+=("$1")
                shift
            done
            ;;
        -*) die "unknown option '$1'" ;;
        *)
            POSITIONAL+=("$1")
            shift
            ;;
    esac
done

[ "${#POSITIONAL[@]}" -ge 1 ] || die "ROOT_CONFIG must be specified"
ROOT_CONFIG="${POSITIONAL[0]}"
CONFIG_NAME="${POSITIONAL[1]:-default}"
[ "${#POSITIONAL[@]}" -le 2 ] ||
    die "too many arguments (expected ROOT_CONFIG [CONFIG_NAME])"

validate_port "$PORT"
validate_name "$CONFIG_NAME"
require_docker

if [ "$NO_VERIFY" -eq 0 ]; then
    config_check_root "$ROOT_CONFIG"
    config_check_image "$ROOT_CONFIG" "$CONFIG_NAME"
fi

confirm_replace "$FORCE"

created=0
cleanup() {
    if [ "$created" -eq 1 ]; then
        docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
    fi
}
trap cleanup ERR

verbose "starting new container '$CONTAINER' from image '$IMAGE' on port $PORT"
if container_exists "$CONTAINER"; then
    run docker stop "$CONTAINER" >/dev/null || true
    run docker rm -v "$CONTAINER" >/dev/null || true
fi

docker_args=(--name "$CONTAINER" -p "$PORT:9000")
[ -n "$LIMIT" ] && docker_args+=(-m "$LIMIT")
run docker container create -it "${docker_args[@]}" \
    --entrypoint bash "$IMAGE" -c \
    'cd /opt/sonarqube && script=$(tar -xOf run.tar.gz run.sh) && eval "$script"'
created=1

"$COMMANDS_DIR/copy-to-container.sh" "$CONFIG_NAME" "$ROOT_CONFIG"

start_args=()
[ "$DEBUG" -eq 1 ] && start_args+=(-ai)
run docker start "${start_args[@]}" "$CONTAINER"
created=0
trap - ERR
