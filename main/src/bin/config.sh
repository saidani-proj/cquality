#!/usr/bin/env bash
# Configuration archive helpers shared by the `config` commands.
set -euo pipefail

if [ -n "${CQUALITY_CONFIG_LOADED:-}" ]; then
    return 0
fi
CQUALITY_CONFIG_LOADED=1

config_check_root() {
    local root_config="$1"
    [ -n "$root_config" ] || die "ROOT_CONFIG must be specified"
    [ -d "$root_config" ] || die "ROOT_CONFIG '$root_config' does not exist"
}

config_prepare_root() {
    local root_config="$1"
    [ -n "$root_config" ] || die "ROOT_CONFIG must be specified"
    if [ -e "$root_config" ] && [ ! -d "$root_config" ]; then
        die "ROOT_CONFIG '$root_config' is not a directory"
    fi
    mkdir -p "$root_config" || die "cannot create ROOT_CONFIG '$root_config'"
}

config_check_image() {
    local root_config="$1" config_name="$2" d
    [ -d "$root_config/$config_name" ] ||
        die "CONFIG_NAME '$config_name' not found in ROOT_CONFIG '$root_config'"
    for d in conf extensions data; do
        [ -f "$root_config/$config_name/$d.tar.gz" ] ||
            die "missing archive: $root_config/$config_name/$d.tar.gz"
    done
}

config_save() {
    local root_config="$1" config_name="$2" no_verify="${3:-0}"
    (
        set -euo pipefail
        validate_name "$config_name"
        require_docker
        if [ "$no_verify" -eq 0 ]; then
            require_container "$CONTAINER"
        fi
        config_prepare_root "$root_config"

        local tmp
        tmp="$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/cquality.XXXXXX")"
        trap 'rm -rf "$tmp"' EXIT

        verbose "saving configuration '$config_name' from '$CONTAINER' into '$root_config/$config_name'"
        "$COMMANDS_DIR/copy-from-container.sh" "$tmp"
        "$COMMANDS_DIR/archive-config.sh" "$config_name" "$tmp" "$root_config"
    )
}

config_load() {
    local root_config="$1" config_name="$2" no_verify="${3:-0}"
    config_check_root "$root_config"
    validate_name "$config_name"
    require_docker
    if [ "$no_verify" -eq 0 ]; then
        config_check_image "$root_config" "$config_name"
        require_container "$CONTAINER"
    fi
    verbose "loading configuration '$config_name' from '$root_config/$config_name' into '$CONTAINER'"
    "$COMMANDS_DIR/copy-to-container.sh" "$config_name" "$root_config"
}

config_list() {
    local root_config="$1" d config_name found=0
    config_check_root "$root_config"
    for d in "$root_config"/*/; do
        [ -d "$d" ] || continue
        config_name="$(basename "$d")"
        if [ -f "$d/conf.tar.gz" ] &&
            [ -f "$d/extensions.tar.gz" ] &&
            [ -f "$d/data.tar.gz" ]; then
            echo "$config_name"
            found=1
        fi
    done
    if [ "$found" -eq 0 ]; then
        echo "no configurations found in $root_config"
    fi
}

config_remove() {
    local root_config="$1" config_name="$2" force="${3:-0}" dir
    config_check_root "$root_config"
    validate_name "$config_name"
    dir="$root_config/$config_name"
    [ -d "$dir" ] ||
        die "CONFIG_NAME '$config_name' not found in ROOT_CONFIG '$root_config'"
    confirm_remove "$dir" "$force"
    rm -rf "$dir"
    echo "removed configuration '$config_name' from '$root_config'"
}

config_save_help() {
    local prog="$1"
    cat <<EOF
Usage : $prog ROOT_CONFIG [CONFIG_NAME] [OPTIONS]

Save the current container configuration into ROOT_CONFIG/CONFIG_NAME.

  ROOT_CONFIG    Directory containing configurations
  CONFIG_NAME    Configuration name (default: default)
  --id [ID]      Container id (container name: cquality-ID)
  --no-verify    Skip container validation
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

config_save_cli() {
    local prog="$1" root_config="" config_name="default" no_verify=0
    shift
    local positional=()
    while [ $# -gt 0 ]; do
        case "$1" in
            --no-verify)
                no_verify=1
                shift
                ;;
            --verbose)
                export CQUALITY_VERBOSE=1
                shift
                ;;
            -h | --help)
                config_save_help "$prog"
                exit 0
                ;;
            --)
                shift
                while [ $# -gt 0 ]; do
                    positional+=("$1")
                    shift
                done
                ;;
            -*) die "unknown option '$1'" ;;
            *)
                positional+=("$1")
                shift
                ;;
        esac
    done
    [ "${#positional[@]}" -ge 1 ] || die "ROOT_CONFIG must be specified"
    root_config="${positional[0]}"
    config_name="${positional[1]:-default}"
    [ "${#positional[@]}" -le 2 ] ||
        die "too many arguments (expected ROOT_CONFIG [CONFIG_NAME])"
    config_save "$root_config" "$config_name" "$no_verify"
}

config_load_help() {
    local prog="$1"
    cat <<EOF
Usage : $prog ROOT_CONFIG [CONFIG_NAME] [OPTIONS]

Load ROOT_CONFIG/CONFIG_NAME into the container.

  ROOT_CONFIG    Directory containing configurations
  CONFIG_NAME    Configuration name (default: default)
  --id [ID]      Container id (container name: cquality-ID)
  --no-verify    Skip archive and container validation
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

config_load_cli() {
    local prog="$1" root_config="" config_name="default" no_verify=0
    shift
    local positional=()
    while [ $# -gt 0 ]; do
        case "$1" in
            --no-verify)
                no_verify=1
                shift
                ;;
            --verbose)
                export CQUALITY_VERBOSE=1
                shift
                ;;
            -h | --help)
                config_load_help "$prog"
                exit 0
                ;;
            --)
                shift
                while [ $# -gt 0 ]; do
                    positional+=("$1")
                    shift
                done
                ;;
            -*) die "unknown option '$1'" ;;
            *)
                positional+=("$1")
                shift
                ;;
        esac
    done
    [ "${#positional[@]}" -ge 1 ] || die "ROOT_CONFIG must be specified"
    root_config="${positional[0]}"
    config_name="${positional[1]:-default}"
    [ "${#positional[@]}" -le 2 ] ||
        die "too many arguments (expected ROOT_CONFIG [CONFIG_NAME])"
    config_load "$root_config" "$config_name" "$no_verify"
}

config_list_help() {
    local prog="$1"
    cat <<EOF
Usage : $prog ROOT_CONFIG

List the configurations found in ROOT_CONFIG.

  ROOT_CONFIG    Directory containing configurations
  --id [ID]      Container id (container name: cquality-ID)
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

config_list_cli() {
    local prog="$1" root_config=""
    shift
    local positional=()
    while [ $# -gt 0 ]; do
        case "$1" in
            --verbose)
                export CQUALITY_VERBOSE=1
                shift
                ;;
            -h | --help)
                config_list_help "$prog"
                exit 0
                ;;
            --)
                shift
                while [ $# -gt 0 ]; do
                    positional+=("$1")
                    shift
                done
                ;;
            -*) die "unknown option '$1'" ;;
            *)
                positional+=("$1")
                shift
                ;;
        esac
    done
    [ "${#positional[@]}" -eq 1 ] || die "ROOT_CONFIG must be specified"
    root_config="${positional[0]}"
    config_list "$root_config"
}

config_remove_help() {
    local prog="$1"
    cat <<EOF
Usage : $prog ROOT_CONFIG CONFIG_NAME [OPTIONS]

Remove ROOT_CONFIG/CONFIG_NAME.

  ROOT_CONFIG    Directory containing configurations
  CONFIG_NAME    Configuration name
  --id [ID]      Container id (container name: cquality-ID)
  --force, --yes Remove without confirmation
  --verbose      Print detailed steps
  --help, -h     Print this help and quit
EOF
}

config_remove_cli() {
    local prog="$1" root_config="" config_name="" force=0
    shift
    local positional=()
    while [ $# -gt 0 ]; do
        case "$1" in
            --force | --yes)
                force=1
                shift
                ;;
            --verbose)
                export CQUALITY_VERBOSE=1
                shift
                ;;
            -h | --help)
                config_remove_help "$prog"
                exit 0
                ;;
            --)
                shift
                while [ $# -gt 0 ]; do
                    positional+=("$1")
                    shift
                done
                ;;
            -*) die "unknown option '$1'" ;;
            *)
                positional+=("$1")
                shift
                ;;
        esac
    done
    [ "${#positional[@]}" -eq 2 ] ||
        die "usage: $prog ROOT_CONFIG CONFIG_NAME [--force]"
    root_config="${positional[0]}"
    config_name="${positional[1]}"
    config_remove "$root_config" "$config_name" "$force"
}
