#!/usr/bin/env bash
# Install qstatus for the current user (~/.local) or system-wide
# (/usr/local, requires root).
# Usage: ./install.sh [--system]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

system=0
for arg in "$@"; do
    case "$arg" in
        --system) system=1 ;;
        -h | --help)
            echo "Usage: ./install.sh [--system]"
            echo "  Install qstatus in ~/.local (default)"
            echo "  --system  Install qstatus system-wide in /usr/local (requires root)"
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
    lib_dir="/usr/local/lib/qstatus"
else
    bin_dir="$HOME/.local/bin"
    lib_dir="$HOME/.local/lib/qstatus"
fi

# The release archive has bin/ next to this script; in the source tree the
# launcher and the jar live flat in src/. At installation both go to bin/.
if [ -f "$here/bin/qstatus.sh" ]; then
    src_bin="$here/bin"
else
    src_bin="$here"
fi

if ! command -v java >/dev/null 2>&1; then
    echo "warning: java not found in PATH; install it before using qstatus (Java 21 or later)" >&2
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
if [ -e "$bin_dir/qstatus" ] || [ -e "$bin_dir/qstatus-uninstall" ] || [ -e "$lib_dir" ]; then
    echo "existing qstatus installation found; replacing it"
    rm -f "$bin_dir/qstatus" "$bin_dir/qstatus-uninstall"
    rm -rf "$lib_dir"
fi

mkdir -p "$lib_dir/bin"
cp "$src_bin/qstatus.sh" "$lib_dir/bin/"
cp "$src_bin"/*.jar "$lib_dir/bin/"
chmod 755 "$lib_dir/bin/qstatus.sh"
ln -sf "$lib_dir/bin/qstatus.sh" "$bin_dir/qstatus"
install -m 755 "$here/uninstall.sh" "$bin_dir/qstatus-uninstall"
echo "installed qstatus to $bin_dir/qstatus"
echo "installed uninstaller to $bin_dir/qstatus-uninstall"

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
                        printf '\n# Added by qstatus installer\nexport PATH="%s:$PATH"\n' "$bin_dir" >>"$rc"
                        echo "added $bin_dir to PATH in $rc"
                        added=1
                    fi
                fi
            done
            case "${SHELL:-}" in
                */zsh)
                    if [ ! -f "$HOME/.zshrc" ]; then
                        printf '# Added by qstatus installer\nexport PATH="%s:$PATH"\n' "$bin_dir" >"$HOME/.zshrc"
                        echo "added $bin_dir to PATH in $HOME/.zshrc"
                        added=1
                    fi
                    ;;
            esac
            if [ "$added" -eq 0 ] && [ "$any_rc" -eq 0 ]; then
                printf '# Added by qstatus installer\nexport PATH="%s:$PATH"\n' "$bin_dir" >"$HOME/.bashrc"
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
