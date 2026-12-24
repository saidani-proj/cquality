#!/bin/bash
set -euo pipefail

# Archives and configuration directories live in the current directory:
# /opt/sonarqube inside the container.

# Validate every archive before touching the current configuration.
for dir in conf extensions data; do
    [ -f "$dir.tar.gz" ] || {
        echo "error: missing $dir.tar.gz" >&2
        exit 1
    }
    if ! tar -tzf "$dir.tar.gz" >/dev/null 2>&1; then
        echo "error: invalid archive $dir.tar.gz" >&2
        exit 1
    fi
done

# Recent official SonarQube images make SONARQUBE_HOME and conf read-only
# (mode 550) for the container user, even though that user owns them. Ask for
# owner write access before staging and replacing the directories.
[ -w . ] || chmod u+w .
for dir in conf extensions data; do
    if [ -e "$dir" ] && [ ! -w "$dir" ]; then
        chmod -R u+w "$dir"
    fi
done

# Extract each archive next to its target, then replace the target contents.
# Target directories can be Docker volume mount points (data, extensions), so
# clear their contents instead of removing the mount point itself.
for dir in conf extensions data; do
    tmp="$(mktemp -d "./.${dir}.XXXXXX")"
    stage="$(mktemp -d "./.${dir}-new.XXXXXX")"
    trap 'rm -rf "$tmp" "$stage"' EXIT
    tar -xzf "$dir.tar.gz" -C "$tmp"

    # Keep the staged payload outside the extraction directory so the
    # flat-archive fallback cannot copy the staging directory into itself.
    if [ -d "$tmp/$dir" ]; then
        mv "$tmp/$dir" "$stage/payload"
    else
        mkdir "$stage/payload"
        cp -a "$tmp/." "$stage/payload/"
    fi

    mkdir -p "$dir"
    shopt -s dotglob nullglob
    for entry in "$dir"/*; do
        rm -rf -- "$entry"
    done
    for entry in "$stage/payload"/*; do
        cp -a -- "$entry" "$dir/"
    done
    shopt -u dotglob nullglob
    rm -rf "$tmp" "$stage"
    trap - EXIT
done

if [ -x ./bin/run.sh ]; then
    exec ./bin/run.sh
elif [ -x ./docker/entrypoint.sh ]; then
    exec ./docker/entrypoint.sh
else
    echo "error: SonarQube entrypoint not found" >&2
    exit 1
fi
