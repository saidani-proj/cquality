#!/usr/bin/env bash
# Uninstall qstatus: remove the commands and the program files.
# Usage: ./uninstall.sh [--system]
set -euo pipefail

system=0
for arg in "$@"; do
    case "$arg" in
        --system) system=1 ;;
        -h | --help)
            echo "Usage: ./uninstall.sh [--system]"
            echo "  Remove qstatus and qstatus-uninstall from ~/.local/bin"
            echo "  --system  Remove the system-wide installation from /usr/local (requires root)"
            exit 0
            ;;
        *)
            echo "error: unknown option '$arg' (expected --system)" >&2
            exit 1
            ;;
    esac
done

if [ "$system" -eq 1 ]; then
    if [ "$(id -u)" -ne 0 ]; then
        echo "error: --system requires root (try: sudo ./uninstall.sh --system)" >&2
        exit 1
    fi
    bin_dir="/usr/local/bin"
    lib_dir="/usr/local/lib/qstatus"
else
    bin_dir="$HOME/.local/bin"
    lib_dir="$HOME/.local/lib/qstatus"
fi

rm -f "$bin_dir/qstatus" "$bin_dir/qstatus-uninstall"
rm -rf "$lib_dir"
echo "removed qstatus from $bin_dir"
