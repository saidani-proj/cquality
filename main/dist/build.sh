#!/usr/bin/env bash
# Build the cquality distribution artifacts in this directory:
#   - cquality-<version>.tar.gz : installation archive (tar.gz is available
#                                   on all Linux distros)
#   - cquality-<version>-install.sh : self-contained installer (template
#                                       plus the archive embedded as base64);
#                                       works from disk or piped from the
#                                       GitHub release without downloading
#                                       the archive separately
#   - cquality-install.sh : symlink to the current versioned installer
#
# The payload is prepared first by ../src/build.sh. Any previously generated
# version is removed before rebuilding, so dist/ only ever holds the current
# version.
#
# Usage: ./build.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(dirname "$here")"
repo_root="$(cd "$root/.." && pwd)"

"$root/src/build.sh"

[ -s "$repo_root/VERSION" ] || {
    echo "error: missing or empty $repo_root/VERSION" >&2
    exit 1
}
version="$(tr -d '[:space:]' < "$repo_root/VERSION")"
[ -n "$version" ] || {
    echo "error: missing or empty $repo_root/VERSION" >&2
    exit 1
}
archive="cquality-${version}.tar.gz"

# Remove the previous version (archives and installers) before rebuilding.
rm -f "$here"/cquality-*.tar.gz "$here"/cquality-*-install.sh \
    "$here/cquality-install.sh"

tmp="$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/cquality-dist.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

# Stage the installation tree: bin/, commands/, docker/, VERSION and the
# install/uninstall scripts at the archive root.
mkdir -p "$tmp/bin" "$tmp/commands" "$tmp/docker"
cp "$root"/src/bin/*.sh "$tmp/bin/"
cp "$root"/src/commands/*.sh "$tmp/commands/"
cp "$root/src/docker/run.tar.gz" "$tmp/docker/"
cp "$repo_root/VERSION" "$tmp/VERSION"
cp "$root/src/install.sh" "$root/src/uninstall.sh" "$tmp/"
chmod 755 "$tmp/install.sh" "$tmp/uninstall.sh" "$tmp"/bin/*.sh "$tmp"/commands/*.sh

# Reproducible archive: stable order, timestamps, ownership and no gzip
# filename/timestamp metadata.
tar --sort=name --mtime='UTC 2020-01-01' --owner=0 --group=0 --numeric-owner \
    -cf - -C "$tmp" bin commands docker VERSION install.sh uninstall.sh |
    gzip -9n > "$here/$archive"

# Build the self-contained installer: the template with the version filled
# in and the archive encoded in base64 inserted where the installer decodes
# its embedded here-document.
installer="$here/cquality-${version}-install.sh"
base64 "$here/$archive" > "$tmp/$archive.b64"
awk -v version="$version" -v payload="$tmp/$archive.b64" '
    $0 == "#__ARCHIVE_BELOW__" {
        while ((getline line < payload) > 0) print line
        close(payload)
        next
    }
    { gsub(/@VERSION@/, version); print }
' "$here/cquality-install.template.sh" > "$installer"
chmod 755 "$installer"

# Versionless symlink to the current installer.
latest_installer="$here/cquality-install.sh"
ln -sf "cquality-${version}-install.sh" "$latest_installer"

echo "built $here/$archive"
echo "built $installer"
echo "built $latest_installer"
