#!/usr/bin/env bash
# shellcheck disable=SC2016
# Install cquality for the current user (~/.local) or system-wide
# (/usr/local, requires root).
# Usage: ./install.sh [--system]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

for cmd in tar gzip base64; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "error: required command '$cmd' not found in PATH" >&2
        exit 1
    fi
done

system=0
for arg in "$@"; do
    case "$arg" in
        --system) system=1 ;;
        -h | --help)
            echo "Usage: ./install.sh [--system]"
            echo "  Install cquality in ~/.local (default)"
            echo "  --system  Install cquality system-wide in /usr/local (requires root)"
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
        echo "error: --system requires root (try: sudo ./install.sh --system)" >&2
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

# The release archive and the source tree both keep bin/, commands/ and
# docker/ next to this script.
src_bin="$here/bin"
src_commands="$here/commands"
src_docker="$here/docker/run.tar.gz"

if ! command -v docker >/dev/null 2>&1; then
    echo "warning: docker not found in PATH; install it before using cquality (e.g. sudo apt install docker.io)" >&2
fi

mkdir -p "$bin_dir" "$(dirname "$lib_dir")"

if [ ! -w "$bin_dir" ]; then
    echo "error: $bin_dir is not writable" >&2
    exit 1
fi

if [ ! -w "$(dirname "$lib_dir")" ]; then
    echo "error: $(dirname "$lib_dir") is not writable" >&2
    exit 1
fi

# Replace an existing installation.
if [ -e "$bin_dir/cquality" ] || [ -L "$bin_dir/cquality" ] ||
    [ -e "$bin_dir/cquality-uninstall" ] || [ -L "$bin_dir/cquality-uninstall" ] ||
    [ -e "$lib_dir" ]; then
    echo "existing cquality installation found; replacing it"
    rm -f "$bin_dir/cquality" "$bin_dir/cquality-uninstall"
    rm -rf "$lib_dir"
fi

version_file="$here/VERSION"
[ -s "$version_file" ] || version_file="$here/../../VERSION"
[ -s "$version_file" ] || {
    echo "error: missing or empty VERSION" >&2
    exit 1
}

mkdir -p "$lib_dir/docker"
cp -R "$src_bin" "$lib_dir/bin"
cp -R "$src_commands" "$lib_dir/commands"
cp "$src_docker" "$lib_dir/docker/run.tar.gz"
cp "$version_file" "$lib_dir/VERSION"
chmod 755 "$lib_dir/bin/"*.sh "$lib_dir"/commands/*.sh
ln -sf "$lib_dir/bin/cquality.sh" "$bin_dir/cquality"
ln -sf "$lib_dir/bin/cquality-uninstall.sh" "$bin_dir/cquality-uninstall"
echo "installed cquality to $bin_dir/cquality"
echo "installed uninstaller to $bin_dir/cquality-uninstall"

# Make sure the install dir is on PATH for bash, zsh and login shells.
if [ "$system" -eq 0 ]; then
    case ":$PATH:" in
        *":$bin_dir:"*) ;;
        *)
            echo "warning: $bin_dir not in PATH" >&2
            added=0
            any_rc=0
            for rc in "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile" "$HOME/.zshrc"; do
                if [ -f "$rc" ]; then
                    any_rc=1
                    has=0
                    grep -qF "$bin_dir" "$rc" 2>/dev/null && has=1
                    if [ "$bin_dir" = "$HOME/.local/bin" ] && grep -qF '$HOME/.local/bin' "$rc" 2>/dev/null; then
                        has=1
                    fi
                    if [ "$has" -eq 0 ]; then
                        printf '\n# Added by cquality installer\nexport PATH="%s:$PATH"\n' "$bin_dir" >>"$rc"
                        echo "added $bin_dir to PATH in $rc"
                        added=1
                    fi
                fi
            done
            case "${SHELL:-}" in
                */zsh)
                    if [ ! -f "$HOME/.zshrc" ]; then
                        printf '# Added by cquality installer\nexport PATH="%s:$PATH"\n' "$bin_dir" >"$HOME/.zshrc"
                        echo "added $bin_dir to PATH in $HOME/.zshrc"
                        added=1
                    fi
                    ;;
            esac
            if [ "$added" -eq 0 ] && [ "$any_rc" -eq 0 ]; then
                printf '# Added by cquality installer\nexport PATH="%s:$PATH"\n' "$bin_dir" >"$HOME/.bashrc"
                echo "added $bin_dir to PATH in $HOME/.bashrc"
                added=1
            fi
            echo "note: run \"export PATH=$bin_dir:\$PATH\" in this shell"
            if [ "$added" -eq 1 ]; then
                echo "note: PATH was added to your shell rc files; exit the terminal and open a new one for it to take effect"
            fi
            ;;
    esac
fi
