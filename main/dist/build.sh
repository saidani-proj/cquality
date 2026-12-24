#!/usr/bin/env bash
# Build the cquality distribution artifacts in this directory:
#   - cquality-<version>.tar.gz : installation archive (tar.gz is available
#                                   on all Linux distros)
#   - cquality-<version>-install.sh : self-contained installer (template
#                                       plus the archive embedded as base64);
#                                       also usable piped from the GitHub
#                                       release, in which case it downloads
#                                       the archive
#   - SHA256SUMS : checksums of the generated artifacts
#
# The payload is prepared first by ../src/build.sh. Any previously generated
# version is removed before rebuilding, so dist/ only ever holds the current
# version.
#
# Usage: ./build.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(dirname "$here")"

"$root/src/build.sh"

version="$(tr -d '[:space:]' < "$root/src/VERSION")"
[ -n "$version" ] || {
    echo "error: missing or empty $root/src/VERSION" >&2
    exit 1
}
archive="cquality-${version}.tar.gz"

# Remove the previous version (archives, installers and checksums) before
# rebuilding.
rm -f "$here"/cquality-*.tar.gz "$here"/cquality-*-install.sh "$here/SHA256SUMS"

tmp="$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/cquality-dist.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

# Stage the installation tree: bin/, commands/, docker/, VERSION and the
# install/uninstall scripts at the archive root.
mkdir -p "$tmp/bin" "$tmp/commands" "$tmp/docker"
cp "$root"/src/bin/*.sh "$tmp/bin/"
cp "$root"/src/commands/*.sh "$tmp/commands/"
cp "$root/src/docker/run.tar.gz" "$tmp/docker/"
cp "$root/src/VERSION" "$tmp/VERSION"
cp "$root/src/install.sh" "$root/src/uninstall.sh" "$tmp/"
chmod 755 "$tmp/install.sh" "$tmp/uninstall.sh" "$tmp"/bin/*.sh "$tmp"/commands/*.sh

# Reproducible archive: stable order, timestamps, ownership and no gzip
# filename/timestamp metadata.
tar --sort=name --mtime='UTC 2020-01-01' --owner=0 --group=0 --numeric-owner \
    -cf - -C "$tmp" bin commands docker VERSION install.sh uninstall.sh |
    gzip -9n > "$here/$archive"

# Build the self-contained installer: the template (with the version filled
# in, for the download fallback) followed by the archive encoded in base64,
# after a marker line that the installer looks for.
installer="$here/cquality-${version}-install.sh"
{
    sed "s|@VERSION@|$version|g" "$here/cquality-install.template.sh"
    printf '\n#__ARCHIVE_BELOW__\n'
    base64 "$here/$archive"
} > "$installer"
chmod 755 "$installer"

if command -v sha256sum > /dev/null 2>&1; then
    (cd "$here" && sha256sum "$archive" "$(basename "$installer")" > SHA256SUMS)
elif command -v shasum > /dev/null 2>&1; then
    (cd "$here" && shasum -a 256 "$archive" "$(basename "$installer")" > SHA256SUMS)
else
    echo "warning: sha256sum/shasum not found; SHA256SUMS not generated" >&2
fi

echo "built $here/$archive"
echo "built $installer"
[ -f "$here/SHA256SUMS" ] && echo "built $here/SHA256SUMS"
