#!/usr/bin/env bash
set -euo pipefail

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"
BIN_DIR="$(dirname "$SCRIPT_PATH")"
# shellcheck source=common.sh
source "$BIN_DIR/common.sh"

VERSION=""
for candidate in "$BIN_DIR/../VERSION" "$BIN_DIR/../../VERSION"; do
    if [ -f "$candidate" ]; then
        VERSION="$(tr -d '[:space:]' <"$candidate")"
        break
    fi
done
[ -n "$VERSION" ] || die "VERSION file not found"

show_help() {
    cat <<'EOF'
Usage : cquality COMMAND [OPTIONS]

cquality, run a custom SonarQube container for your project

Options :
   --help, -h       Print this help and quit
   --version, -v    Print current version and quit
   -n, --name [N]   Container name, default value : cquality
   --image [N]      SonarQube image name, default value : sonarqube
   --port [P]       Exposed port, default value : 9000
   --limit [L]      Memory limit (example 800m), default value : no limit
   --debug          Debug, default value : no debug
   --force, --yes   Replace or remove without confirmation
   --no-verify      Skip configuration and container validation
   --verbose        Print detailed steps

Commands :
   new         Start new cquality container using custom configuration
   factory     Start new cquality container using factory configuration
   config      Save, load, list or remove a configuration
   start       Start stopped cquality container
   stop        Stop running cquality container
   restart     Restart cquality container
   status      Show cquality container status
   logs        Show SonarQube logs
   help        Print this help and quit
   version     Print current version and quit

Run 'cquality COMMAND --help' for more information on a command
See https://github.com/saidani-proj/cquality for more details and examples
EOF
}

args=()
while [ $# -gt 0 ]; do
    case "$1" in
        --verbose)
            export CQUALITY_VERBOSE=1
            shift
            ;;
        -n | --name)
            require_value "$1" "${2:-}"
            export CQUALITY_CONTAINER="$2"
            shift 2
            ;;
        -n=* | --name=*)
            container="${1#*=}"
            [ -n "$container" ] || die "option '${1%%=*}' requires a value"
            export CQUALITY_CONTAINER="$container"
            shift
            ;;
        *)
            args+=("$1")
            shift
            ;;
    esac
done
set -- "${args[@]}"
validate_container_name "${CQUALITY_CONTAINER:-cquality}"

case "${1:-}" in
    -h | --help | help)
        show_help
        ;;
    -v | --version | version)
        echo "$VERSION"
        ;;
    new)
        shift
        exec "$COMMANDS_DIR/start-new.sh" "$@"
        ;;
    factory)
        shift
        exec "$COMMANDS_DIR/start-factory.sh" "$@"
        ;;
    config)
        shift
        exec "$COMMANDS_DIR/config.sh" "$@"
        ;;
    start)
        shift
        exec "$COMMANDS_DIR/start.sh" "$@"
        ;;
    stop)
        shift
        exec "$COMMANDS_DIR/stop.sh" "$@"
        ;;
    restart)
        shift
        exec "$COMMANDS_DIR/restart.sh" "$@"
        ;;
    status)
        shift
        exec "$COMMANDS_DIR/status.sh" "$@"
        ;;
    logs)
        shift
        exec "$COMMANDS_DIR/logs.sh" "$@"
        ;;
    "")
        echo "Command must be specified" >&2
        show_help
        exit 1
        ;;
    *)
        echo "Unknown command '$1'" >&2
        echo "Only 'new', 'factory', 'config', 'start', 'stop', 'restart', 'status', 'logs', 'help' and 'version' are accepted" >&2
        show_help
        exit 1
        ;;
esac
