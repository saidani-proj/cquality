#!/usr/bin/env bash
# Build the qstatus distribution artifacts in this directory:
#   - qstatus-<version>.tar.gz : installation archive (tar.gz is
#                                       available on all Linux distros)
#   - qstatus-<version>-install.sh : self-contained installer
#                                           (template plus the archive embedded
#                                           as base64); works from disk or piped
#                                           from the GitHub release without
#                                           downloading the archive separately
#   - qstatus-install.sh : versionless copy of the current installer for
#                          stable "latest" download links
#
# The sources are built first by ../src/build.sh, which stages the runnable
# jar in src/. This script then packages that jar. Any previously generated
# version is removed first, so dist/ only ever holds the current version.
#
# Usage: ./build.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(dirname "$here")"

"$root/src/build.sh"

pom="$root/app/pom.xml"
version="$(sed -n 's:.*<version>\([0-9][0-9.]*\)</version>.*:\1:p' "$pom" | head -1)"
[ -n "$version" ] || version="0.0.0"

jar="qstatus-${version}-jar-with-dependencies.jar"
jar_path="$root/src/$jar"
if [ ! -f "$jar_path" ]; then
    echo "error: $jar was not produced by src/build.sh" >&2
    exit 1
fi

archive="qstatus-${version}.tar.gz"
installer="qstatus-${version}-install.sh"

# Remove the previous version (archives and installers) before rebuilding.
rm -f "$here"/qstatus-*.tar.gz "$here"/qstatus-*-install.sh \
    "$here/qstatus-install.sh"

tmp="$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/qstatus-dist.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

# Stage the installation tree: the launcher and the jar in bin/, and the
# install/uninstall scripts at the archive root.
mkdir -p "$tmp/bin"
cp "$root/src/qstatus.sh" "$tmp/bin/"
cp "$jar_path" "$tmp/bin/"
cp "$root/src/install.sh" "$root/src/uninstall.sh" "$tmp/"
chmod 755 "$tmp/install.sh" "$tmp/uninstall.sh" "$tmp/bin/qstatus.sh"

tar -czf "$here/$archive" -C "$tmp" bin install.sh uninstall.sh

# Build the self-contained installer: the template with the version filled
# in and the archive encoded in base64 inserted where the installer decodes
# its embedded here-document.
base64 "$here/$archive" > "$tmp/$archive.b64"
awk -v version="$version" -v payload="$tmp/$archive.b64" '
    $0 == "#__ARCHIVE_BELOW__" {
        while ((getline line < payload) > 0) print line
        close(payload)
        next
    }
    { gsub(/@VERSION@/, version); print }
' "$here/qstatus-install.template.sh" >"$here/$installer"
chmod 755 "$here/$installer"

# Versionless alias for stable release/latest installation links.
latest_installer="$here/qstatus-install.sh"
cp "$here/$installer" "$latest_installer"
chmod 755 "$latest_installer"

echo "built $here/$archive"
echo "built $here/$installer"
echo "built $latest_installer"
