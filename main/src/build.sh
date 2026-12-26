#!/usr/bin/env bash
# Build the cquality runtime payload staged in this directory.
#
# cquality has no compiler: this checks that every shell script parses,
# runs ShellCheck/shfmt when available, and refreshes the docker archive
# (docker/run.tar.gz) from docker/run.sh, so dist/ always packages the
# current payload.
#
# Usage: ./build.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
repo_root="$(cd "$here/../.." && pwd)"

[ -s "$repo_root/VERSION" ] || {
    echo "error: missing or empty $repo_root/VERSION" >&2
    exit 1
}

find "$here" -name '*.sh' -type f -print0 | while IFS= read -r -d '' script; do
    bash -n "$script"
done

scripts=()
while IFS= read -r -d '' script; do
    scripts+=("$script")
done < <(find "$here" -name '*.sh' -type f -print0)

if command -v shellcheck >/dev/null 2>&1; then
    shellcheck -x -P SCRIPTDIR "${scripts[@]}"
else
    echo "note: shellcheck not found; skipping"
fi

if command -v shfmt >/dev/null 2>&1; then
    if ! shfmt -d -i 4 -ci "${scripts[@]}"; then
        echo "error: shfmt reported formatting differences" >&2
        exit 1
    fi
else
    echo "note: shfmt not found; skipping"
fi

bash "$here/docker/archive-run.sh"

echo "built $here/docker/run.tar.gz"
