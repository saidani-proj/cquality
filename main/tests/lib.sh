#!/usr/bin/env bash
# Shared helpers for cquality (`main`) test cases.
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$TESTS_DIR/.." && pwd)"
SOURCE_CQUALITY="$PROJECT_DIR/src/bin/cquality.sh"
INSTALL_SH="$PROJECT_DIR/src/install.sh"
UNINSTALL_SH="$PROJECT_DIR/src/uninstall.sh"
BUILD_SH="$PROJECT_DIR/dist/build.sh"
VERSION_FILE="$PROJECT_DIR/../VERSION"

# The source tree and the installed (release) layout both keep bin/, commands/
# and docker/ side by side:
#   <root>/bin/cquality.sh, <root>/commands/, <root>/docker/run.tar.gz
# Functional tests run against a staged copy of that layout.
stage_runtime() {
    local runtime="$TEST_DIR/runtime"
    mkdir -p "$runtime/bin" "$runtime/commands" "$runtime/docker"
    cp "$PROJECT_DIR"/src/bin/*.sh "$runtime/bin/"
    cp "$PROJECT_DIR"/src/commands/*.sh "$runtime/commands/"
    cp "$PROJECT_DIR/src/docker/run.tar.gz" "$runtime/docker/"
    cp "$VERSION_FILE" "$runtime/VERSION"
    chmod 755 "$runtime"/bin/*.sh "$runtime"/commands/*.sh
    export RUNTIME_DIR="$runtime"
    export CQUALITY="$runtime/bin/cquality.sh"
}

# Build a PATH without any docker command, for "docker is not installed"
# cases. A real docker must not leak in from the host, otherwise these cases
# would silently test the opposite of what they claim.
make_nodocker_path() {
    local original_path="$PATH" cmd p
    mkdir -p "$TEST_DIR/nodocker-bin"
    for cmd in bash sh env id mkdir dirname basename cp chmod ln install \
               grep sed cat cut head tail tr rm mv mktemp tar gzip realpath \
               readlink stat timeout curl wget find sort uniq wc ls base64; do
        p="$(PATH="$original_path" command -v "$cmd" 2>/dev/null || true)"
        [ -n "$p" ] && ln -sf "$p" "$TEST_DIR/nodocker-bin/$cmd"
    done
    export PATH="$TEST_DIR/nodocker-bin:$TEST_DIR/bin"
}

setup_env() {
    export TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/cquality-test.XXXXXX")"
    export HOME="$TEST_DIR/home"
    mkdir -p "$HOME"
    export XDG_RUNTIME_DIR="$TEST_DIR/runtime-dir"
    mkdir -p "$XDG_RUNTIME_DIR"
    export MOCK_STATE="$TEST_DIR/state"; : > "$MOCK_STATE"
    export MOCK_DOCKER_LOG="$TEST_DIR/docker.log"; : > "$MOCK_DOCKER_LOG"
    export MOCK_CONTAINER_DIR="$TEST_DIR/container"
    mkdir -p "$MOCK_CONTAINER_DIR/opt/sonarqube"
    mkdir -p "$TEST_DIR/bin"
    if [ -z "${DOCKER_ABSENT:-}" ]; then
        cp "$TESTS_DIR/docker_mock.sh" "$TEST_DIR/bin/docker"
        chmod +x "$TEST_DIR/bin/docker"
        export PATH="$TEST_DIR/bin:$PATH"
    else
        make_nodocker_path
    fi
    stage_runtime
    chmod +x "$INSTALL_SH" "$UNINSTALL_SH" "$BUILD_SH" 2>/dev/null || true
    cd "$TEST_DIR" || exit 1
}

seed_container() { echo "$1:$2" >> "$MOCK_STATE"; }

seed_container_images() {
    local d
    mkdir -p "$MOCK_CONTAINER_DIR/opt/sonarqube"
    for d in conf extensions data; do
        mkdir -p "$MOCK_CONTAINER_DIR/opt/sonarqube/$d"
        printf '%s-from-container\n' "$d" > "$MOCK_CONTAINER_DIR/opt/sonarqube/$d/content.txt"
    done
}

# Create ROOT_CONFIG/CONFIG_NAME/{conf,extensions,data}.tar.gz fixtures.
make_image_root() {
    local root="$1" name="${2:-default}" src d
    src="$TEST_DIR/img-src-$name"
    mkdir -p "$root/$name" "$src"
    for d in conf extensions data; do
        mkdir -p "$src/$d"
        printf '%s-from-%s\n' "$d" "$name" > "$src/$d/content.txt"
        tar -czf "$root/$name/$d.tar.gz" -C "$src" "$d"
    done
}

# Copy src/ and dist/ to a scratch tree so build.sh never overwrites the
# checked-in distribution archive.
stage_project_copy() {
    export STAGED_PROJECT="$TEST_DIR/staged-project"
    mkdir -p "$STAGED_PROJECT"
    cp -R "$PROJECT_DIR/src" "$PROJECT_DIR/dist" "$STAGED_PROJECT/"
    cp "$PROJECT_DIR/.shellcheckrc" "$STAGED_PROJECT/"
    cp "$VERSION_FILE" "$STAGED_PROJECT/../VERSION"
}

build_project_copy() { (cd "$STAGED_PROJECT/dist" && ./build.sh); }

built_archive() {
    local f
    for f in "$STAGED_PROJECT"/dist/cquality-*.tar.gz; do
        [ -f "$f" ] || continue
        printf '%s\n' "$f"
        return 0
    done
    return 1
}

fail() { echo "FAIL: $*" >&2; exit 1; }
skip() { echo "SKIP: $*"; exit 0; }

assert_eq() { [ "$1" = "$2" ] || fail "expected '$2', got '$1' ($3)"; }
assert_contains() {
    case "$1" in
        *"$2"*) ;;
        *) echo "--- output ---"; printf '%s\n' "$1"; fail "expected output to contain: $2" ;;
    esac
}
assert_log_contains() { assert_contains "$(cat "$MOCK_DOCKER_LOG")" "$1"; }
assert_log_not_contains() {
    case "$(cat "$MOCK_DOCKER_LOG")" in
        *"$1"*) echo "--- docker log ---"; cat "$MOCK_DOCKER_LOG"; fail "did not expect docker call containing: $1" ;;
    esac
}
assert_file_exists() { [ -e "$1" ] || fail "expected file to exist: $1"; }
assert_file_missing() { [ ! -e "$1" ] || fail "expected file to be absent: $1"; }
assert_archive_contains() {
    tar -tzf "$1" | grep -x "$2" >/dev/null || fail "archive $1 does not contain $2"
}

cleanup() { [ -n "${TEST_DIR:-}" ] && /bin/rm -rf "$TEST_DIR"; }
trap cleanup EXIT
