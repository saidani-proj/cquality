#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"

show_help() {
    cat <<'EOF'
Usage : cquality config save ROOT_CONFIG [CONFIG_NAME]
Usage : cquality config load ROOT_CONFIG [CONFIG_NAME]
Usage : cquality config list ROOT_CONFIG
Usage : cquality config remove ROOT_CONFIG CONFIG_NAME

Save, load, list or remove a cquality configuration

  ROOT_CONFIG    Directory containing configurations
  CONFIG_NAME    Configuration name (default: default)
  --id [ID]      Container id (container name: cquality-ID)
  --no-verify    Skip configuration and container validation
  --force, --yes Remove without confirmation
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

case "${1:-}" in
    save)
        shift
        exec "$COMMANDS_DIR/config-save.sh" "$@"
        ;;
    load)
        shift
        exec "$COMMANDS_DIR/config-load.sh" "$@"
        ;;
    list)
        shift
        exec "$COMMANDS_DIR/config-list.sh" "$@"
        ;;
    remove)
        shift
        exec "$COMMANDS_DIR/config-remove.sh" "$@"
        ;;
    -h | --help)
        show_help
        ;;
    "")
        echo "Config command must be specified" >&2
        echo "Only 'save', 'load', 'list', 'remove' are accepted" >&2
        show_help
        exit 1
        ;;
    *)
        echo "Unknown config command '$1'" >&2
        echo "Only 'save', 'load', 'list', 'remove' are accepted" >&2
        show_help
        exit 1
        ;;
esac
