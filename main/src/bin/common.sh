#!/usr/bin/env bash
# Shared helpers for cquality commands.
# shellcheck disable=SC2034
#
# This file is sourced, never executed directly. It resolves the layout where
# bin/, commands/ and docker/ live side by side, in both the source tree and
# an installed release.
set -euo pipefail

if [ -n "${CQUALITY_COMMON_LOADED:-}" ]; then
    return 0
fi
CQUALITY_COMMON_LOADED=1

COMMON_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$COMMON_DIR"
COMMANDS_DIR="$(cd "$BIN_DIR/../commands" && pwd)"

DOCKER_DIR="$(cd "$BIN_DIR/../docker" && pwd)"

if [ -n "${CQUALITY_ID:-}" ]; then
    CONTAINER="cquality-${CQUALITY_ID}"
else
    CONTAINER="cquality"
fi

die() {
    echo "error: $*" >&2
    exit 1
}

warn() {
    echo "warning: $*" >&2
}

verbose() {
    [ "${CQUALITY_VERBOSE:-0}" = "1" ] || return 0
    echo "verbose: $*" >&2
}

run() {
    verbose "running: $*"
    "$@"
}

require_docker() {
    command -v docker >/dev/null 2>&1 ||
        die "docker not found in PATH; install Docker first (e.g. sudo apt install docker.io)"
}

container_exists() {
    docker ps -a --format '{{.Names}}' 2>/dev/null | grep -Fx "$1" >/dev/null
}

require_container() {
    container_exists "$1" || die "container '$1' does not exist"
}

require_value() {
    local option="$1" value="${2:-}"
    [ -n "$value" ] || die "option '$option' requires a value"
}

validate_port() {
    local port="$1"
    case "$port" in
        '' | *[!0-9]*) die "invalid port '$port' (expected 1-65535)" ;;
    esac
    if [ "$port" -lt 1 ] || [ "$port" -gt 65535 ]; then
        die "invalid port '$port' (expected 1-65535)"
    fi
}

validate_name() {
    local config_name="$1"
    [ -n "$config_name" ] || die "CONFIG_NAME must be specified"
    case "$config_name" in
        . | ..) die "invalid CONFIG_NAME '$config_name'" ;;
        */* | *\\*) die "invalid CONFIG_NAME '$config_name' (must not contain '/')" ;;
        *[!A-Za-z0-9._-]*) die "invalid CONFIG_NAME '$config_name' (allowed: letters, digits, '.', '_', '-')" ;;
    esac
}

validate_container_name() {
    local container="$1"
    [ -n "$container" ] || die "container name must be specified"
    case "$container" in
        [A-Za-z0-9]*) ;;
        *) die "invalid container name '$container' (must start with a letter or digit)" ;;
    esac
    case "$container" in
        *[!A-Za-z0-9._-]*) die "invalid container name '$container' (allowed: letters, digits, '.', '_', '-')" ;;
    esac
}

confirm_replace() {
    local force="$1"
    [ "$force" -eq 1 ] && return 0
    container_exists "$CONTAINER" || return 0
    if [ ! -t 0 ]; then
        die "container '$CONTAINER' already exists; use --force to replace it"
    fi
    printf "Container '%s' already exists. Replace it? [y/N] " "$CONTAINER" >&2
    local answer
    read -r answer || answer=""
    case "$answer" in
        y | Y | yes | YES) ;;
        *) die "aborted" ;;
    esac
}

confirm_remove() {
    local target="$1" force="$2"
    [ "$force" -eq 1 ] && return 0
    if [ ! -t 0 ]; then
        die "refusing to remove '$target' without --force"
    fi
    printf "Remove '%s'? [y/N] " "$target" >&2
    local answer
    read -r answer || answer=""
    case "$answer" in
        y | Y | yes | YES) ;;
        *) die "aborted" ;;
    esac
}
