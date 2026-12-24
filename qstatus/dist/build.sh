#!/usr/bin/env bash
# Build the qstatus distribution artifacts in this directory:
#   - qstatus-<version>.tar.gz : installation archive (tar.gz is
#                                       available on all Linux distros)
#   - qstatus-<version>-install.sh : self-contained installer
#                                           (template plus the archive embedded
#                                           as base64); also usable piped from
#                                           the GitHub release, in which case it
#                                           downloads the archive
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
rm -f "$here"/qstatus-*.tar.gz "$here"/qstatus-*-install.sh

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

# Build the self-contained installer: the template (with the version filled
# in, for the download fallback) followed by the archive encoded in base64,
# after a marker line that the installer looks for.
{
    sed "s|@VERSION@|$version|g" "$here/qstatus-install.template.sh"
    printf '\n#__ARCHIVE_BELOW__\n'
    base64 "$here/$archive"
} >"$here/$installer"
chmod 755 "$here/$installer"

echo "built $here/$archive"
echo "built $here/$installer"
