#!/usr/bin/env bash
# Uninstall cquality: remove the command and the program files.
#
# This is the real implementation. It lives in bin/ so the installer can
# link it to cquality-uninstall and the release archive can ship it.
# Usage: cquality-uninstall [--system] [--dry-run] [--keep-data] [--force]
set -euo pipefail

script_path="$(realpath "${BASH_SOURCE[0]}")"
bin_path="$(dirname "$script_path")"
# shellcheck source=common.sh
source "$bin_path/common.sh"

prog="${CQUALITY_UNINSTALL_PROG:-cquality-uninstall}"

show_help() {
    cat <<EOF
Usage: $prog [OPTIONS]

Remove cquality and cquality-uninstall from ~/.local/bin

  --system    Remove the system-wide installation from /usr/local (requires root)
  --id [ID]
              Container id to remove (container name: cquality-ID, default: cquality)
  --dry-run   Print what would be removed, without changing anything
  --keep-data Keep the cquality container (Docker images are kept)
  --force, --yes
              Do not ask for confirmation
  --help, -h  Print this help and quit
EOF
}

system=0
dry_run=0
keep_data=0
force=0
container_id="${CQUALITY_ID:-}"
while [ $# -gt 0 ]; do
    case "$1" in
        --system)
            system=1
            shift
            ;;
        --dry-run)
            dry_run=1
            shift
            ;;
        --keep-data)
            keep_data=1
            shift
            ;;
        --force | --yes)
            force=1
            shift
            ;;
        --id)
            require_value "$1" "${2:-}"
            container_id="$2"
            shift 2
            ;;
        --id=*)
            container_id="${1#*=}"
            [ -n "$container_id" ] || die "option '${1%%=*}' requires a value"
            shift
            ;;
        -h | --help)
            show_help
            exit 0
            ;;
        *)
            echo "error: unknown option '$1' (expected --system, --id, --dry-run, --keep-data or --force)" >&2
            exit 1
            ;;
    esac
done
if [ -n "$container_id" ]; then
    CONTAINER="cquality-${container_id}"
else
    CONTAINER="cquality"
fi
validate_container_name "$CONTAINER"

if [ "$system" -eq 1 ]; then
    if [ "$(id -u)" -ne 0 ]; then
        echo "error: --system requires root (try: sudo $prog --system)" >&2
        exit 1
    fi
    bin_dir="/usr/local/bin"
    lib_dir="/usr/local/lib/cquality"
else
    if [ -z "${HOME:-}" ]; then
        echo "error: HOME is not set" >&2
        exit 1
    fi
    bin_dir="$HOME/.local/bin"
    lib_dir="$HOME/.local/lib/cquality"
fi

if [ "$dry_run" -eq 1 ]; then
    echo "would remove $bin_dir/cquality"
    echo "would remove $bin_dir/cquality-uninstall"
    echo "would remove $lib_dir"
    if [ "$keep_data" -eq 1 ]; then
        echo "would keep container $CONTAINER"
    else
        echo "would remove container $CONTAINER"
    fi
    exit 0
fi

if [ "$force" -eq 0 ]; then
    if [ ! -t 0 ]; then
        die "refusing to remove cquality without --force"
    fi
    printf "Remove the cquality installation? [y/N] " >&2
    read -r answer || answer=""
    case "$answer" in
        y | Y | yes | YES) ;;
        *) die "aborted" ;;
    esac
fi

rm -f "$bin_dir/cquality" "$bin_dir/cquality-uninstall"
rm -rf "$lib_dir"
echo "removed cquality from $bin_dir"

if [ "$keep_data" -eq 1 ]; then
    echo "kept container $CONTAINER"
elif command -v docker >/dev/null 2>&1; then
    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
    echo "removed container $CONTAINER"
else
    warn "docker not found; container '$CONTAINER' left untouched"
fi
