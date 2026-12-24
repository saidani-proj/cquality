#!/bin/bash

jar_dir="$(dirname "$(realpath "$0")")"
jar="$(find "$jar_dir" -maxdepth 1 -name 'qstatus-*-jar-with-dependencies.jar' 2>/dev/null | sort -V | tail -1)"

if [ -z "$jar" ]; then
    echo "error: qstatus jar not found in $jar_dir" >&2
    exit 1
fi

exec java -jar "$jar" "$@"
