#!/usr/bin/env bash
# Build qstatus from source and stage the runnable jar in this
# directory. Only one version is kept: any previously staged jar is removed
# before the new one is copied.
#
# Usage: ./build.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(dirname "$here")"
pom="$root/app/pom.xml"

version="$(sed -n 's:.*<version>\([0-9][0-9.]*\)</version>.*:\1:p' "$pom" | head -1)"
[ -n "$version" ] || version="0.0.0"

jar="qstatus-${version}-jar-with-dependencies.jar"

echo "building $jar with Maven Wrapper..."
"$root/app/mvnw" -f "$pom" -B -DskipTests package

# Drop any previously staged jar so src/ never holds several versions.
rm -f "$here"/qstatus-*-jar-with-dependencies.jar
cp "$root/app/target/$jar" "$here/"

echo "built $here/$jar"
