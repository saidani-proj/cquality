#!/usr/bin/env bash
# Mock docker for cquality tests.
#
# Every call is appended to $MOCK_DOCKER_LOG. Container state is tracked in
# $MOCK_STATE as "name:created|running|stopped". The container filesystem is
# simulated under $MOCK_CONTAINER_DIR, so `docker cp` really moves files
# between the host test directory and the fake container.
set -u

echo "docker $*" >> "${MOCK_DOCKER_LOG:-/dev/null}"
cmd="${1:-}"; shift || true

# `docker container create ...` behaves like `docker create ...`.
if [ "$cmd" = "container" ]; then
    cmd="${1:-}"; shift || true
fi

status() {
    [ -f "$MOCK_STATE" ] || return 0
    grep -E "^$1:" "$MOCK_STATE" | head -1 | cut -d: -f2 || true
}

set_status() {
    local tmp="$MOCK_STATE.tmp"
    grep -vE "^$1:" "$MOCK_STATE" > "$tmp" 2>/dev/null || true
    echo "$1:$2" >> "$tmp"
    mv "$tmp" "$MOCK_STATE"
}

rm_status() {
    grep -vE "^$1:" "$MOCK_STATE" > "$MOCK_STATE.tmp" 2>/dev/null || true
    mv "$MOCK_STATE.tmp" "$MOCK_STATE"
}

parse_name() {
    local name=""
    while [ $# -gt 0 ]; do
        case "$1" in
            --name)   name="${2:-}"; shift 2 ;;
            --name=*) name="${1#*=}"; shift ;;
            *)        shift ;;
        esac
    done
    printf '%s' "$name"
}

container_path() {
    local ref="$1"
    local rel="${ref#*:}"
    printf '%s/%s' "$MOCK_CONTAINER_DIR" "${rel#/}"
}

copy_from_container() {
    local src="$1" dest="$2" name srcpath
    name="${src%%:*}"
    [ -n "$(status "$name")" ] || { echo "Error response from daemon: No such container: $name" >&2; exit 1; }
    srcpath="$(container_path "$src")"
    [ -e "$srcpath" ] || { echo "Error: No such container:path: $src" >&2; exit 1; }
    if [ "$dest" = "-" ]; then
        if [ -n "${MOCK_CP_TAR_MODE:-}" ]; then
            tar -cf - --owner=12345 --group=12345 --mode="$MOCK_CP_TAR_MODE" \
                -C "$(dirname "$srcpath")" "$(basename "$srcpath")"
        else
            tar -cf - -C "$(dirname "$srcpath")" "$(basename "$srcpath")"
        fi
        return
    fi
    if [ -d "$dest" ]; then
        dest="$dest/$(basename "$srcpath")"
    fi
    mkdir -p "$(dirname "$dest")"
    cp -a "$srcpath" "$dest"
    if [ -n "${MOCK_CP_TAR_MODE:-}" ]; then
        chmod -R "$MOCK_CP_TAR_MODE" "$dest"
    fi
}

copy_to_container() {
    local src="$1" dest="$2" name destpath
    name="${dest%%:*}"
    [ -n "$(status "$name")" ] || { echo "Error response from daemon: No such container: $name" >&2; exit 1; }
    [ -e "$src" ] || { echo "Error: No such file or directory: $src" >&2; exit 1; }
    destpath="$(container_path "$dest")"
    if [ -d "$destpath" ] || [ "${dest%/}" != "$dest" ]; then
        destpath="$destpath/$(basename "$src")"
    fi
    mkdir -p "$(dirname "$destpath")"
    cp -a "$src" "$destpath"
}

case "$cmd" in
    create)
        name="$(parse_name "$@")"
        [ -n "$name" ] || { echo "Error: missing --name" >&2; exit 1; }
        if [ -n "$(status "$name")" ]; then
            echo "Error response from daemon: Conflict. The container name \"/$name\" is already in use" >&2
            exit 1
        fi
        set_status "$name" created
        echo "$name"
        ;;
    run)
        name=""
        detach=0
        while [ $# -gt 0 ]; do
            case "$1" in
                --name)    name="${2:-}"; shift 2 ;;
                --name=*)  name="${1#*=}"; shift ;;
                -d|--detach) detach=1; shift ;;
                *)         shift ;;
            esac
        done
        [ -n "$name" ] || name="mock-$RANDOM"
        if [ -n "$(status "$name")" ]; then
            echo "Error response from daemon: Conflict. The container name \"/$name\" is already in use" >&2
            exit 1
        fi
        set_status "$name" running
        if [ "$detach" -eq 1 ]; then
            echo "$name"
        else
            echo "FAKE_ATTACH: docker run $name"
        fi
        ;;
    start)
        attach=0
        name=""
        while [ $# -gt 0 ]; do
            case "$1" in
                -ai|-ia|-a|-i|--attach) attach=1 ;;
                -*) ;;
                *) name="$1" ;;
            esac
            shift
        done
        [ -n "$name" ] || { echo "Error: missing container name" >&2; exit 1; }
        [ -n "$(status "$name")" ] || { echo "Error response from daemon: No such container: $name" >&2; exit 1; }
        set_status "$name" running
        echo "$name"
        if [ "$attach" -eq 1 ]; then
            echo "FAKE_ATTACH: docker start $name"
        fi
        exit 0
        ;;
    stop)
        name=""
        for a in "$@"; do case "$a" in -*) ;; *) name="$a" ;; esac; done
        [ -n "$name" ] || { echo "Error: missing container name" >&2; exit 1; }
        [ -n "$(status "$name")" ] || { echo "Error response from daemon: No such container: $name" >&2; exit 1; }
        set_status "$name" stopped
        echo "$name"
        ;;
    rm)
        name=""
        for a in "$@"; do case "$a" in -*) ;; *) name="$a" ;; esac; done
        [ -n "$name" ] || { echo "Error: missing container name" >&2; exit 1; }
        [ -n "$(status "$name")" ] || { echo "Error response from daemon: No such container: $name" >&2; exit 1; }
        rm_status "$name"
        echo "$name"
        ;;
    ps)
        # Supports: docker ps -a --format '{{.Names}}'
        if [ -f "$MOCK_STATE" ]; then cut -d: -f1 "$MOCK_STATE"; fi
        ;;
    inspect)
        name=""
        for a in "$@"; do case "$a" in -*) ;; *) name="$a" ;; esac; done
        [ -n "$name" ] || { echo "Error: missing container name" >&2; exit 1; }
        [ -n "$(status "$name")" ] || { echo "Error: No such object: $name" >&2; exit 1; }
        echo "$(status "$name")"
        ;;
    logs)
        name=""
        for a in "$@"; do case "$a" in -*) ;; *) name="$a" ;; esac; done
        [ -n "$name" ] || { echo "Error: missing container name" >&2; exit 1; }
        [ -n "$(status "$name")" ] || { echo "Error: No such container: $name" >&2; exit 1; }
        echo "fake sonarqube log for $name"
        ;;
    restart)
        name=""
        for a in "$@"; do case "$a" in -*) ;; *) name="$a" ;; esac; done
        [ -n "$name" ] || { echo "Error: missing container name" >&2; exit 1; }
        [ -n "$(status "$name")" ] || { echo "Error: No such container: $name" >&2; exit 1; }
        set_status "$name" running
        echo "$name"
        ;;
    cp)
        while [ $# -gt 0 ]; do
            case "$1" in
                -a|-L|--archive|--follow-link) shift ;;
                --*) shift ;;
                *) break ;;
            esac
        done
        src="${1:-}"; dest="${2:-}"
        [ -n "$src" ] && [ -n "$dest" ] || { echo "Error: docker cp needs a source and a destination" >&2; exit 1; }
        case "$src" in
            *:*) copy_from_container "$src" "$dest" ;;
        esac
        case "$dest" in
            *:*) copy_to_container "$src" "$dest" ;;
        esac
        ;;
    *)
        echo "Error: mock docker does not implement '$cmd'" >&2
        exit 1
        ;;
esac
