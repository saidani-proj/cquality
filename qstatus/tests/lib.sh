#!/usr/bin/env bash
# Shared helpers for qstatus (`qstatus/src`) test cases.
#
# These tests cover the source-side tooling — install.sh, uninstall.sh,
# build.sh, qstatus.sh and the dist packaging — not the Java code in
# app/ (which has its own JUnit suite).
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$TESTS_DIR/.." && pwd)"
REPO_DIR="$(cd "$PROJECT_DIR/.." && pwd)"
WORKFLOW_FILE="$REPO_DIR/.github/workflows/qstatus-code-quality.yml"
SRC_DIR="$PROJECT_DIR/src"
DIST_DIR="$PROJECT_DIR/dist"

INSTALL_SH="$SRC_DIR/install.sh"
UNINSTALL_SH="$SRC_DIR/uninstall.sh"
BUILD_SH="$SRC_DIR/build.sh"
DIST_BUILD_SH="$DIST_DIR/build.sh"
LAUNCHER="$SRC_DIR/qstatus.sh"

ORIGINAL_PATH="$PATH"

PROJECT_VERSION="$(sed -n 's:.*<version>\([0-9][0-9.]*\)</version>.*:\1:p' "$PROJECT_DIR/app/pom.xml" | head -1)"
[ -n "$PROJECT_VERSION" ] || PROJECT_VERSION="0.0.0"
JAR_NAME="qstatus-${PROJECT_VERSION}-jar-with-dependencies.jar"

# The Maven Wrapper and Java are replaced by mocks so the src tests never need
# a real toolchain and never compile the app: the launcher only has to resolve
# the jar, and build.sh only has to stage what the wrapper produced.
install_mocks() {
    mkdir -p "$TEST_DIR/mock-bin"

    cat >"$TEST_DIR/mock-bin/java" <<'EOF'
#!/usr/bin/env bash
printf 'java %s\n' "$*" >> "${MOCK_JAVA_LOG:-/dev/null}"
if [ "${1:-}" = "-jar" ]; then
    shift
    jar="${1:-}"; shift
    [ -f "$jar" ] || { echo "mock java: jar not found: $jar" >&2; exit 1; }
    case "${1:-}" in
        --version|-v) echo "1.0.0"; exit 0 ;;
        *) echo "FAKE_JAVA"; exit 0 ;;
    esac
fi
exit 1
EOF

    cat >"$TEST_DIR/mock-bin/mvnw" <<'EOF'
#!/usr/bin/env bash
printf 'mvnw %s\n' "$*" >> "${MOCK_MVN_LOG:-/dev/null}"
pom=""
while [ $# -gt 0 ]; do
    case "$1" in
        -f) pom="${2:-}"; shift 2 ;;
        *) shift ;;
    esac
done
[ -n "$pom" ] || { echo "mock mvnw: missing -f <pom>" >&2; exit 1; }
[ -f "$pom" ] || { echo "mock mvnw: pom not found: $pom" >&2; exit 1; }
version="$(sed -n 's:.*<version>\([0-9][0-9.]*\)</version>.*:\1:p' "$pom" | head -1)"
[ -n "$version" ] || version="0.0.0"
target="$(cd "$(dirname "$pom")" && pwd)/target"
mkdir -p "$target"
printf 'fake jar\n' > "$target/qstatus-${version}-jar-with-dependencies.jar"
echo "mock mvnw: package done"
EOF

    cat >"$TEST_DIR/mock-bin/mvn" <<'EOF'
#!/usr/bin/env bash
printf 'mvn %s\n' "$*" >> "${MOCK_MVN_LOG:-/dev/null}"
echo "mock mvn: build.sh must use the Maven Wrapper, not system mvn" >&2
exit 1
EOF

    chmod 755 "$TEST_DIR/mock-bin/java" "$TEST_DIR/mock-bin/mvnw" "$TEST_DIR/mock-bin/mvn"
}

setup_env() {
    export TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/qstatus-test.XXXXXX")"
    export HOME="$TEST_DIR/home"
    mkdir -p "$HOME"
    export XDG_RUNTIME_DIR="$TEST_DIR/runtime-dir"
    mkdir -p "$XDG_RUNTIME_DIR"
    export MOCK_JAVA_LOG="$TEST_DIR/java.log"
    : >"$MOCK_JAVA_LOG"
    export MOCK_MVN_LOG="$TEST_DIR/mvn.log"
    : >"$MOCK_MVN_LOG"
    install_mocks
    export PATH="$TEST_DIR/mock-bin:$ORIGINAL_PATH"
    export INSTALLED="$HOME/.local/bin/qstatus"
    stage_project_copy
    cd "$TEST_DIR" || exit 1
}

# Copy src/, dist/ and the pom to a scratch tree so tests never need a jar
# checked in next to the sources and never modify the repository. A fake jar
# stands in for the Maven output; the launcher and installer only need a file
# with the expected name, and build tests replace it.
stage_project_copy() {
    export STAGED_PROJECT="$TEST_DIR/staged-project"
    rm -rf "$STAGED_PROJECT"
    mkdir -p "$STAGED_PROJECT/app"
    cp -R "$PROJECT_DIR/src" "$PROJECT_DIR/dist" "$STAGED_PROJECT/"
    cp "$PROJECT_DIR/app/pom.xml" "$STAGED_PROJECT/app/"
    cp "$TEST_DIR/mock-bin/mvnw" "$STAGED_PROJECT/app/mvnw"
    chmod 755 "$STAGED_PROJECT/app/mvnw"
    rm -f "$STAGED_PROJECT/src"/*.jar
    printf 'fake jar\n' >"$STAGED_PROJECT/src/$JAR_NAME"
    export SRC_DIR="$STAGED_PROJECT/src"
    export DIST_DIR="$STAGED_PROJECT/dist"
    export INSTALL_SH="$SRC_DIR/install.sh"
    export UNINSTALL_SH="$SRC_DIR/uninstall.sh"
    export BUILD_SH="$SRC_DIR/build.sh"
    export DIST_BUILD_SH="$DIST_DIR/build.sh"
    export LAUNCHER="$SRC_DIR/qstatus.sh"
}

build_src_copy() { (cd "$STAGED_PROJECT/src" && ./build.sh); }
build_dist_copy() { (cd "$STAGED_PROJECT/dist" && ./build.sh); }

# Extract the run script of the "Wait for SonarQube" step so tests exercise
# the exact readiness loop used by the code-quality workflow.
wait_for_sonarqube_step() {
    python3 - "$WORKFLOW_FILE" <<'PY'
import sys
import yaml

with open(sys.argv[1]) as stream:
    workflow = yaml.safe_load(stream)
for step in workflow["jobs"]["code-quality"]["steps"]:
    if step.get("name") == "Wait for SonarQube":
        sys.stdout.write(step["run"])
        break
else:
    raise SystemExit("Wait for SonarQube step not found")
PY
}

built_archive() {
    local f
    for f in "$STAGED_PROJECT"/dist/qstatus-*.tar.gz; do
        [ -f "$f" ] || continue
        printf '%s\n' "$f"
        return 0
    done
    return 1
}

fail() {
    echo "FAIL: $*" >&2
    exit 1
}
skip() {
    echo "SKIP: $*"
    exit 0
}

assert_eq() { [ "$1" = "$2" ] || fail "expected '$2', got '$1' ($3)"; }
assert_contains() {
    case "$1" in
        *"$2"*) ;;
        *)
            echo "--- output ---"
            printf '%s\n' "$1"
            fail "expected output to contain: $2"
            ;;
    esac
}
assert_file_exists() { [ -e "$1" ] || fail "expected file to exist: $1"; }
assert_file_missing() { [ ! -e "$1" ] || fail "expected file to be absent: $1"; }
assert_archive_contains() {
    tar -tzf "$1" | grep -x "$2" >/dev/null || fail "archive $1 does not contain $2"
}
assert_archive_missing() {
    if tar -tzf "$1" | grep -x "$2" >/dev/null; then
        fail "archive $1 should not contain $2"
    fi
}

cleanup() { [ -n "${TEST_DIR:-}" ] && /bin/rm -rf "$TEST_DIR"; }
trap cleanup EXIT
