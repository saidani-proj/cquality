#!/usr/bin/env bash
# Source-tree and release-archive launcher for the uninstaller payload.
# The real implementation lives in bin/cquality-uninstall.sh.
# Usage: ./uninstall.sh [--system]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

if [ -x "$here/bin/cquality-uninstall.sh" ]; then
    payload="$here/bin/cquality-uninstall.sh"
else
    echo "error: cquality uninstaller payload not found" >&2
    exit 1
fi

# Keep the historical "./uninstall.sh" wording in help/error messages when
# this launcher is used, while the installed command reports its own name.
prog="./$(basename "$0")"
export CQUALITY_UNINSTALL_PROG="$prog"
exec "$payload" "$@"
