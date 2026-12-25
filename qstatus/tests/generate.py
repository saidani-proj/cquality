#!/usr/bin/env python3
"""Generate one test script per leaf case in CASES.yaml."""
import glob
import os
import re
import stat
import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = yaml.safe_load(open(os.path.join(HERE, 'CASES.yaml')))

LEAVES = []


def walk(nodes, prefix):
    for n in nodes:
        path = n['name'] if not prefix else f"{prefix}.{n['name']}"
        if 'children' in n:
            walk(n['children'], path)
        else:
            LEAVES.append((path, n))


walk(DATA['cases'], '')


def cmd_subst(c):
    c = c.replace('./dist/build.sh', '"$DIST_BUILD_SH"')
    c = c.replace('./build.sh', '"$BUILD_SH"')
    c = c.replace('./install.sh', '"$INSTALL_SH"')
    c = c.replace('./uninstall.sh', '"$UNINSTALL_SH"')
    c = re.sub(r'\bqstatus\.sh\b', '"$LAUNCHER"', c)
    c = re.sub(r'\bqstatus\b(?![-.])', '"$INSTALLED"', c)
    return c


def code_check(expect):
    m = re.search(r'code\s+(\d+)', expect)
    if m:
        return f'assert_eq "$code" "{m.group(1)}" "exit code"'
    if re.search(r'non[- ]?zero|non nul', expect, re.I):
        return '[ "$code" -ne 0 ] || fail "expected non-zero exit code"'
    return ':'


def literal_checks(expect):
    lines = []
    for lit in re.findall(r'"([^"]+)"', expect):
        lines.append(f'assert_contains "$out" "{lit}"')
    if re.search(r'usage', expect, re.I):
        lines.append('assert_contains "$out" "Usage"')
    return '\n'.join(lines)


# Bodies that override the generic template.
OVERRIDES = {
    "launcher.missing_jar": '''setup_env
mkdir -p "$TEST_DIR/app"
cp "$LAUNCHER" "$TEST_DIR/app/"
out="$("$TEST_DIR/app/qstatus.sh" 2>&1)"
code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "jar not found"
''',
    "launcher.picks_latest": '''setup_env
mkdir -p "$TEST_DIR/app"
cp "$LAUNCHER" "$TEST_DIR/app/"
for v in 1.0.0 2.0.0; do
    printf 'fake jar\\n' >"$TEST_DIR/app/qstatus-$v-jar-with-dependencies.jar"
done
out="$("$TEST_DIR/app/qstatus.sh" --version 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$(cat "$MOCK_JAVA_LOG")" "qstatus-2.0.0-jar-with-dependencies.jar"
''',
    "launcher.runs_jar": '''setup_env
out="$("$LAUNCHER" --version 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
assert_contains "$(cat "$MOCK_JAVA_LOG")" "-jar"
''',
    "install.default_user": '''setup_env
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_contains "$out" "installed uninstaller to"
[ -L "$HOME/.local/bin/qstatus" ] || fail "qstatus should be a symlink on PATH"
[ -x "$HOME/.local/bin/qstatus-uninstall" ] || fail "uninstaller not installed"
[ -f "$HOME/.local/lib/qstatus/bin/qstatus.sh" ] || fail "launcher not installed"
[ -f "$HOME/.local/lib/qstatus/bin/$JAR_NAME" ] || fail "jar not installed in bin/"
[ ! -e "$HOME/.local/lib/qstatus/jar" ] || fail "jar must not live in a jar/ folder"
assert_eq "$(stat -c %a "$HOME/.local/lib/qstatus/bin/qstatus.sh")" "755" "launcher mode"
''',
    "install.system_requires_root": '''setup_env
if [ "$(id -u)" = "0" ]; then skip "already root"; fi
out="$("$INSTALL_SH" --system 2>&1)"
code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "requires root"
''',
    "install.bin_not_writable": '''setup_env
mkdir -p "$HOME/.local/bin"
chmod 555 "$HOME/.local/bin"
if [ "$(id -u)" = "0" ]; then skip "root bypasses permission bits"; fi
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "is not writable"
[ ! -e "$HOME/.local/lib/qstatus" ] || fail "nothing should be installed"
''',
    "install.lib_parent_not_writable": '''setup_env
mkdir -p "$HOME/.local/lib"
chmod 555 "$HOME/.local/lib"
if [ "$(id -u)" = "0" ]; then skip "root bypasses permission bits"; fi
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "is not writable"
[ ! -e "$HOME/.local/lib/qstatus" ] || fail "nothing should be installed"
''',
    "install.replaces_existing": '''setup_env
"$INSTALL_SH" >/dev/null
echo marker >"$HOME/.local/lib/qstatus/marker"
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "existing qstatus installation found; replacing it"
assert_file_missing "$HOME/.local/lib/qstatus/marker"
[ -x "$HOME/.local/bin/qstatus" ] || fail "qstatus should be reinstalled"
''',
    "install.adds_path_to_rc": '''setup_env
printf '# user rc\\n' >"$HOME/.bashrc"
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "not in PATH"
assert_contains "$out" "added $HOME/.local/bin to PATH in $HOME/.bashrc"
grep -qF "$HOME/.local/bin" "$HOME/.bashrc" || fail "PATH not added to .bashrc"
''',
    "install.path_already_present": '''setup_env
export PATH="$HOME/.local/bin:$PATH"
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
case "$out" in
    *"not in PATH"*) fail "should not warn when bin dir is already in PATH" ;;
esac
assert_file_missing "$HOME/.bashrc"
''',
    "install.zsh_rc": '''setup_env
export SHELL=/usr/bin/zsh
out="$("$INSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_file_exists "$HOME/.zshrc"
grep -qF "$HOME/.local/bin" "$HOME/.zshrc" || fail "PATH not added to .zshrc"
''',
    "uninstall.default_user": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$UNINSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed qstatus from"
assert_file_missing "$HOME/.local/bin/qstatus"
assert_file_missing "$HOME/.local/bin/qstatus-uninstall"
assert_file_missing "$HOME/.local/lib/qstatus"
''',
    "uninstall.system_requires_root": '''setup_env
if [ "$(id -u)" = "0" ]; then skip "already root"; fi
out="$("$UNINSTALL_SH" --system 2>&1)"
code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "requires root"
''',
    "uninstall.idempotent": '''setup_env
out="$("$UNINSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed qstatus from"
''',
    "uninstall.roundtrip": '''setup_env
"$INSTALL_SH" >/dev/null
echo keep >"$HOME/.local/bin/keep-me"
out="$("$UNINSTALL_SH" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_file_missing "$HOME/.local/bin/qstatus"
assert_file_missing "$HOME/.local/bin/qstatus-uninstall"
assert_file_missing "$HOME/.local/lib/qstatus"
assert_file_exists "$HOME/.local/bin/keep-me"
''',
    "uninstall.installed_uninstaller": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/qstatus-uninstall" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed qstatus from"
assert_file_missing "$HOME/.local/bin/qstatus"
assert_file_missing "$HOME/.local/lib/qstatus"
''',
    "installed.version": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
assert_contains "$(cat "$MOCK_JAVA_LOG")" "lib/qstatus/bin/$JAR_NAME"
''',
    "build.builds_jar": '''setup_env
stage_project_copy
out="$(build_src_copy 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "built "
assert_file_exists "$STAGED_PROJECT/src/$JAR_NAME"
assert_eq "$(find "$STAGED_PROJECT/src" -maxdepth 1 -name 'qstatus-*-jar-with-dependencies.jar' | wc -l)" "1" "single jar"
''',
    "build.replaces_old_version": '''setup_env
stage_project_copy
printf 'old\\n' >"$STAGED_PROJECT/src/qstatus-0.9.0-jar-with-dependencies.jar"
build_src_copy >/dev/null 2>&1 || fail "src build failed"
assert_file_missing "$STAGED_PROJECT/src/qstatus-0.9.0-jar-with-dependencies.jar"
assert_file_exists "$STAGED_PROJECT/src/$JAR_NAME"
assert_eq "$(find "$STAGED_PROJECT/src" -maxdepth 1 -name 'qstatus-*-jar-with-dependencies.jar' | wc -l)" "1" "single jar"
''',
    "build.calls_maven": '''setup_env
stage_project_copy
build_src_copy >/dev/null 2>&1 || fail "src build failed"
log="$(cat "$MOCK_MVN_LOG")"
assert_contains "$log" "mvnw -f $STAGED_PROJECT/app/pom.xml"
assert_contains "$log" "-DskipTests"
assert_contains "$log" "package"
''',
    "distribution.build_archive": '''setup_env
stage_project_copy
out="$(build_dist_copy 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
archive="$(built_archive)"
[[ -n "$archive" ]] || fail "no archive was built"
assert_eq "$(basename "$archive")" "qstatus-1.0.0.tar.gz" "archive name"
installer="${archive%.tar.gz}-install.sh"
[[ -x "$installer" ]] || fail "installer should be executable"
latest_installer="$STAGED_PROJECT/dist/qstatus-install.sh"
[[ -L "$latest_installer" ]] || fail "versionless installer should be a symlink"
assert_eq "$(readlink "$latest_installer")" "$(basename "$installer")" "versionless installer target"
[[ -x "$latest_installer" ]] || fail "versionless installer should resolve to the versioned installer"
assert_contains "$out" "built "
''',
    "distribution.archive_layout": '''setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
archive="$(built_archive)"
for member in bin/qstatus.sh "bin/$JAR_NAME" install.sh uninstall.sh; do
    assert_archive_contains "$archive" "$member"
done
assert_archive_missing "$archive" "jar/"
assert_archive_missing "$archive" "jar/$JAR_NAME"
case "$(tar -tvzf "$archive" bin/qstatus.sh)" in
    *"-rwxr-xr-x"*) ;;
    *) fail "qstatus.sh should be executable in the archive" ;;
esac
''',
    "distribution.replaces_old_version": '''setup_env
stage_project_copy
printf 'old\\n' >"$STAGED_PROJECT/dist/qstatus-0.9.0.tar.gz"
printf 'old\\n' >"$STAGED_PROJECT/dist/qstatus-0.9.0-install.sh"
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
assert_file_missing "$STAGED_PROJECT/dist/qstatus-0.9.0.tar.gz"
assert_file_missing "$STAGED_PROJECT/dist/qstatus-0.9.0-install.sh"
assert_eq "$(find "$STAGED_PROJECT/dist" -maxdepth 1 -name 'qstatus-*.tar.gz' | wc -l)" "1" "single archive"
assert_eq "$(find "$STAGED_PROJECT/dist" -maxdepth 1 -name 'qstatus-*-install.sh' | wc -l)" "1" "single installer"
''',
    "distribution.extracted_install": '''setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
archive="$(built_archive)"
mkdir -p "$TEST_DIR/extract"
tar -xzf "$archive" -C "$TEST_DIR/extract"
out="$(cd "$TEST_DIR/extract" && ./install.sh 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_file_exists "$HOME/.local/lib/qstatus/bin/$JAR_NAME"
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
''',
    "distribution.self_contained_install": '''setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
archive="$(built_archive)"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
mkdir -p "$TEST_DIR/solo"
cp "$installer" "$TEST_DIR/solo/"
out="$(cd "$TEST_DIR/solo" && ./"$(basename "$installer")" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_file_exists "$HOME/.local/lib/qstatus/bin/$JAR_NAME"
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
''',
    "distribution.piped_install": '''setup_env
stage_project_copy
build_dist_copy >/dev/null 2>&1 || fail "dist build failed"
installer="$STAGED_PROJECT/dist/qstatus-1.0.0-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
out="$(cat "$installer" | bash 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed qstatus to"
assert_file_exists "$HOME/.local/lib/qstatus/bin/$JAR_NAME"
out="$("$HOME/.local/bin/qstatus" --version 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
''',
    "workflow.wait_for_up": '''setup_env
cat >"$TEST_DIR/mock-bin/curl" <<'EOF'
#!/usr/bin/env bash
count_file="${MOCK_CURL_COUNT:?}"
count=0
[ -f "$count_file" ] && count="$(cat "$count_file")"
count=$((count + 1))
printf '%s\\n' "$count" >"$count_file"
if [ "$count" -eq 1 ]; then
    exit 7
fi
if [ "$count" -eq 2 ]; then
    printf '{"status":"STARTING"}\\n'
    exit 0
fi
printf '{"status":"UP"}\\n'
EOF
cat >"$TEST_DIR/mock-bin/sleep" <<'EOF'
#!/usr/bin/env bash
printf '%s\\n' "$*" >>"${MOCK_SLEEP_LOG:?}"
EOF
cat >"$TEST_DIR/mock-bin/qstatus" <<'EOF'
#!/usr/bin/env bash
printf '%s\\n' "$*" >>"${MOCK_QSTATUS_LOG:?}"
EOF
chmod 755 "$TEST_DIR/mock-bin/curl" "$TEST_DIR/mock-bin/sleep" "$TEST_DIR/mock-bin/qstatus"
export MOCK_CURL_COUNT="$TEST_DIR/curl.count"
export MOCK_SLEEP_LOG="$TEST_DIR/sleep.log"
export MOCK_QSTATUS_LOG="$TEST_DIR/qstatus.log"
export SONAR_URL="http://localhost:9000"
export SONAR_USER_TOKEN="squ_test_token"
: >"$MOCK_SLEEP_LOG"
: >"$MOCK_QSTATUS_LOG"
out="$(bash -c "$(wait_for_sonarqube_step)" 2>&1)"
code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "SonarQube is UP"
assert_eq "$(cat "$MOCK_CURL_COUNT")" "3" "curl attempts"
assert_eq "$(wc -l <"$MOCK_SLEEP_LOG" | tr -d ' ')" "2" "sleep calls"
assert_eq "$(cat "$MOCK_QSTATUS_LOG")" "--check --count 60 --sleep 10000 --url http://localhost:9000 --token squ_test_token" "qstatus arguments"
''',
    "workflow.wait_for_up_timeout": '''setup_env
cat >"$TEST_DIR/mock-bin/curl" <<'EOF'
#!/usr/bin/env bash
printf '{"status":"STARTING"}\\n'
EOF
cat >"$TEST_DIR/mock-bin/sleep" <<'EOF'
#!/usr/bin/env bash
printf 'sleep\\n' >>"${MOCK_SLEEP_LOG:?}"
EOF
cat >"$TEST_DIR/mock-bin/qstatus" <<'EOF'
#!/usr/bin/env bash
printf 'qstatus called\\n' >>"${MOCK_QSTATUS_LOG:?}"
EOF
chmod 755 "$TEST_DIR/mock-bin/curl" "$TEST_DIR/mock-bin/sleep" "$TEST_DIR/mock-bin/qstatus"
export MOCK_SLEEP_LOG="$TEST_DIR/sleep.log"
export MOCK_QSTATUS_LOG="$TEST_DIR/qstatus.log"
export SONAR_URL="http://localhost:9000"
export SONAR_USER_TOKEN="squ_test_token"
: >"$MOCK_SLEEP_LOG"
: >"$MOCK_QSTATUS_LOG"
out="$(bash -c "$(wait_for_sonarqube_step)" 2>&1)"
code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "SonarQube did not become ready"
assert_eq "$(wc -l <"$MOCK_SLEEP_LOG" | tr -d ' ')" "59" "sleep calls"
assert_eq "$(wc -l <"$MOCK_QSTATUS_LOG" | tr -d ' ')" "0" "qstatus calls"
''',
}

CASES_DIR = os.path.join(HERE, 'cases')
os.makedirs(CASES_DIR, exist_ok=True)

# Remove scripts whose case no longer exists in CASES.yaml (stale files).
expected = {p.replace('.', '__') + '.sh' for p, _ in LEAVES}
for old in glob.glob(os.path.join(CASES_DIR, '*.sh')):
    if os.path.basename(old) not in expected:
        os.remove(old)
        print('removed stale', old)

for path, node in LEAVES:
    expect = node.get('expect', '')
    context = node.get('context', '')
    context_line = f'# Context: {context}' if context else '# Context:'
    if path in OVERRIDES:
        body = OVERRIDES[path]
    else:
        cmd = cmd_subst(node.get('command', ''))
        body = f'''setup_env
out="$({cmd} 2>&1)"
code=$?
{code_check(expect)}
{literal_checks(expect)}
'''
    script = f'''#!/usr/bin/env bash
# Case:   {path}
# Command: {node.get("command", "(see body)")}
{context_line}
# Expect:  {expect}
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
{body}
echo "ok: {path}"
'''
    fname = path.replace('.', '__') + '.sh'
    fpath = os.path.join(CASES_DIR, fname)
    with open(fpath, 'w') as f:
        f.write(script)
    os.chmod(fpath, os.stat(fpath).st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
    print('wrote', fpath)
