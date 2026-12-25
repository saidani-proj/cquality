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
    c = re.sub(r'\bcquality\b(?![-.])', '"$CQUALITY"', c)
    c = c.replace('./install.sh', '"$INSTALL_SH"')
    c = c.replace('./uninstall.sh', '"$UNINSTALL_SH"')
    c = c.replace('./dist/build.sh', '"$BUILD_SH"')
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


# Bodies that override the generic template. Each must start with setup_env
# (or export DOCKER_ABSENT=1 before setup_env).
OVERRIDES = {
    "new.default": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality"
assert_log_contains "docker rm -v cquality"
assert_log_contains "docker container create -it --name cquality -p 9000:9000"
assert_log_contains '--entrypoint bash sonarqube -c cd /opt/sonarqube && script=$(tar -xOf run.tar.gz run.sh) && eval "$script"'
assert_log_contains "docker cp $root/default/conf.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/default/extensions.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/default/data.tar.gz cquality:/opt/sonarqube"
assert_log_contains "/docker/run.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker start cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "new.named": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" hotspot
seed_container cquality stopped
out="$("$CQUALITY" new "$root" hotspot --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker cp $root/hotspot/conf.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/hotspot/extensions.tar.gz cquality:/opt/sonarqube"
assert_log_contains "docker cp $root/hotspot/data.tar.gz cquality:/opt/sonarqube"
assert_log_not_contains "$root/default"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "new.named_port_limit": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" hotspot
out="$("$CQUALITY" new "$root" hotspot --port 9100 --limit 850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "-p 9100:9000"
assert_log_contains "-m 850m"
assert_log_contains "docker cp $root/hotspot/conf.tar.gz cquality:/opt/sonarqube"
''',
    "new.image_option": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --image sonarqube:7.9-community 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "--entrypoint bash sonarqube:7.9-community -c"
''',
    "new.option_equals": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --image=sonarqube:7.9-community --port=9100 --limit=850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "--entrypoint bash sonarqube:7.9-community -c"
assert_log_contains "-p 9100:9000"
assert_log_contains "-m 850m"
''',
    "new.no_force_aborts": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
out="$("$CQUALITY" new "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "use --force"
assert_log_not_contains "docker container create"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "container should be untouched"
''',
    "new.verbose": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --force --verbose 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "verbose: starting new container"
''',
    "new.port": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --port 9100 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "-p 9100:9000"
''',
    "new.limit": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --limit 850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "-m 850m"
''',
    "new.debug": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" --debug 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start -ai cquality"
assert_contains "$out" "FAKE_ATTACH"
''',
    "new.replaces_existing": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality running
out="$("$CQUALITY" new "$root" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
stop_line=$(grep -n 'docker stop cquality' "$MOCK_DOCKER_LOG" | head -1 | cut -d: -f1)
rm_line=$(grep -n 'docker rm -v cquality' "$MOCK_DOCKER_LOG" | head -1 | cut -d: -f1)
create_line=$(grep -n 'docker container create' "$MOCK_DOCKER_LOG" | head -1 | cut -d: -f1)
[ "$stop_line" -lt "$rm_line" ] || fail "stop must happen before rm"
[ "$rm_line" -lt "$create_line" ] || fail "rm must happen before create"
assert_eq "$(grep -c '^cquality:' "$MOCK_STATE")" "1" "single container state"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "new.missing_image": '''setup_env
root="$TEST_DIR/images"; mkdir -p "$root/default"
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --force 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "missing archive"
assert_log_not_contains "docker container create"
assert_log_not_contains "docker start cquality"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "existing container should be untouched"
''',
    "new.missing_image_no_verify": '''setup_env
root="$TEST_DIR/images"; mkdir -p "$root/default"
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --force --no-verify 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_log_contains "docker container create"
assert_log_not_contains "docker start cquality"
grep -q '^cquality:' "$MOCK_STATE" && fail "failed container should be cleaned up"
''',
    "new.docker_missing": '''export DOCKER_ABSENT=1
setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" new "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "docker"
''',
    "factory.default": '''setup_env
out="$("$CQUALITY" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "factory.port_limit": '''setup_env
out="$("$CQUALITY" factory --port 9100 --limit 850m 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9100:9000 -m 850m sonarqube"
''',
    "factory.image_option": '''setup_env
out="$("$CQUALITY" factory --image sonarqube:7.9-community 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube:7.9-community"
''',
    "factory.option_equals": '''setup_env
out="$("$CQUALITY" factory --image=sonarqube:7.9-community --port=9100 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9100:9000 sonarqube:7.9-community"
''',
    "factory.no_force_aborts": '''setup_env
seed_container cquality running
out="$("$CQUALITY" factory 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "use --force"
assert_log_not_contains "docker run"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container should be untouched"
''',
    "factory.debug": '''setup_env
out="$("$CQUALITY" factory --debug 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -p 9000:9000 sonarqube"
assert_contains "$out" "FAKE_ATTACH"
''',
    "factory.replaces_existing": '''setup_env
seed_container cquality running
out="$("$CQUALITY" factory --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality"
assert_log_contains "docker rm -v cquality"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "factory.docker_missing": '''export DOCKER_ABSENT=1
setup_env
out="$("$CQUALITY" factory 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "docker"
''',
    "container_id.new_with_id": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
seed_container cquality-demo stopped
out="$("$CQUALITY" new "$root" --id demo --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality-demo"
assert_log_contains "docker rm -v cquality-demo"
grep -qx 'docker stop cquality' "$MOCK_DOCKER_LOG" && fail "default container should be untouched"
assert_log_contains "docker container create -it --name cquality-demo -p 9000:9000"
assert_log_contains "docker cp $root/default/conf.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "docker cp $root/default/extensions.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "docker cp $root/default/data.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "/docker/run.tar.gz cquality-demo:/opt/sonarqube"
assert_log_contains "docker start cquality-demo"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"
''',
    "container_id.factory_with_id": '''setup_env
out="$("$CQUALITY" --id demo factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality-demo -d -p 9000:9000 sonarqube"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"
grep -q '^cquality:' "$MOCK_STATE" && fail "default container should not be created"
''',
    "container_id.equals": '''setup_env
out="$("$CQUALITY" factory --id=demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality-demo -d -p 9000:9000 sonarqube"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"
''',
    "container_id.lifecycle": '''setup_env
seed_container cquality-demo stopped
seed_container cquality stopped
out="$("$CQUALITY" --id demo start 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start cquality-demo"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not started"
out="$("$CQUALITY" stop --id demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker stop cquality-demo"
grep -q '^cquality-demo:stopped' "$MOCK_STATE" || fail "identified container not stopped"
out="$("$CQUALITY" restart --id=demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker restart cquality-demo"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not restarted"
out="$("$CQUALITY" status --id demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "cquality-demo: running"
out="$("$CQUALITY" --id demo logs 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker logs cquality-demo"
for cmd in "docker start cquality" "docker stop cquality" "docker restart cquality"; do
    grep -qx "$cmd" "$MOCK_DOCKER_LOG" && fail "default container should be untouched"
done
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"
''',
    "container_id.config": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality-demo stopped
seed_container_images
out="$("$CQUALITY" --id demo config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker cp cquality-demo:/opt/sonarqube/conf -"
assert_log_contains "docker cp cquality-demo:/opt/sonarqube/extensions -"
assert_log_contains "docker cp cquality-demo:/opt/sonarqube/data -"
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
done
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "container 'cquality' does not exist"
''',
    "container_id.env_var": '''setup_env
export CQUALITY_ID=demo
out="$("$CQUALITY" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality-demo -d -p 9000:9000 sonarqube"
grep -q '^cquality-demo:running' "$MOCK_STATE" || fail "identified container not running"
''',
    "container_id.replaces_with_id": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality-demo stopped
seed_container cquality stopped
out="$("$CQUALITY" new "$root" --id demo 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "container 'cquality-demo' already exists; use --force"
assert_log_not_contains "docker container create"
grep -q '^cquality-demo:stopped' "$MOCK_STATE" || fail "identified container should be untouched"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "default container should be untouched"
''',
    "container_id.uninstall_removes_with_id": '''setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality-demo running
out="$("$UNINSTALL_SH" --force --id demo 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed container cquality-demo"
assert_file_missing "$HOME/.local/bin/cquality"
grep -q '^cquality-demo:' "$MOCK_STATE" && fail "identified container should be removed"
''',
    "list.containers": '''setup_env
seed_container cquality running
seed_container cquality-demo stopped
seed_container unrelated running
out="$("$CQUALITY" list 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "cquality"
assert_contains "$out" "cquality-demo"
case "$out" in
    *unrelated*) fail "list should not include unrelated containers" ;;
esac
''',
    "start.default": '''setup_env
seed_container cquality stopped
out="$("$CQUALITY" start 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Start cquality container..."
assert_log_contains "docker start cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "start.debug": '''setup_env
seed_container cquality stopped
out="$("$CQUALITY" start --debug 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker start -ai cquality"
assert_contains "$out" "FAKE_ATTACH"
''',
    "start.missing": '''setup_env
out="$("$CQUALITY" start 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "No such container"
''',
    "stop.default": '''setup_env
seed_container cquality running
out="$("$CQUALITY" stop 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "Stop cquality container..."
assert_log_contains "docker stop cquality"
grep -q '^cquality:stopped' "$MOCK_STATE" || fail "container not stopped"
''',
    "stop.missing": '''setup_env
out="$("$CQUALITY" stop 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "No such container"
''',
    "restart.default": '''setup_env
seed_container cquality stopped
out="$("$CQUALITY" restart 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker restart cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "restart.missing": '''setup_env
out="$("$CQUALITY" restart 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "No such container"
''',
    "status.running": '''setup_env
seed_container cquality running
out="$("$CQUALITY" status 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "cquality: running"
''',
    "status.missing": '''setup_env
out="$("$CQUALITY" status 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "cquality: not found"
''',
    "logs.default": '''setup_env
seed_container cquality running
out="$("$CQUALITY" logs 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "fake sonarqube log for cquality"
assert_log_contains "docker logs cquality"
''',
    "logs.follow": '''setup_env
seed_container cquality running
out="$("$CQUALITY" logs -f 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker logs -f cquality"
''',
    "logs.missing": '''setup_env
out="$("$CQUALITY" logs 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "does not exist"
''',
    "config_save.default": '''setup_env
seed_container cquality stopped
seed_container_images
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
done
assert_log_contains "docker cp cquality:/opt/sonarqube/conf -"
[ -z "$(ls -A "$XDG_RUNTIME_DIR")" ] || fail "temporary save directory not removed"
''',
    "config_save.create_root": '''setup_env
seed_container cquality stopped
seed_container_images
root="$TEST_DIR/images/new-configs"
[ ! -e "$root" ] || fail "test root should start absent"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
[ -d "$root" ] || fail "ROOT_CONFIG should be created"
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
done
''',
    "config_save.restricted_permissions": '''setup_env
export MOCK_CP_TAR_MODE=000
seed_container cquality stopped
seed_container_images
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
[ "$code" -eq 0 ] || printf '%s\\n' "$out" >&2
for d in conf extensions data; do
    assert_file_exists "$root/default/$d.tar.gz"
    tar -tzf "$root/default/$d.tar.gz" | grep -Fx "$d/content.txt" >/dev/null ||
        fail "$d archive should contain $d/content.txt"
done
''',
    "config_save.excludes_regenerable_data": '''setup_env
seed_container cquality stopped
seed_container_images
mkdir -p "$MOCK_CONTAINER_DIR/opt/sonarqube/data/web/deploy/plugins/java" \\
    "$MOCK_CONTAINER_DIR/opt/sonarqube/data/es9/indices/abc"
printf 'plugin\\n' > "$MOCK_CONTAINER_DIR/opt/sonarqube/data/web/deploy/plugins/java/plugin.jar"
printf 'index\\n' > "$MOCK_CONTAINER_DIR/opt/sonarqube/data/es9/indices/abc/index"
printf 'database\\n' > "$MOCK_CONTAINER_DIR/opt/sonarqube/data/sonar.mv.db"
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config save "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
listing="$(tar -tzf "$root/default/data.tar.gz")"
printf '%s\\n' "$listing" | grep -Fx "data/content.txt" >/dev/null ||
    fail "data archive should contain data/content.txt"
printf '%s\\n' "$listing" | grep -Fx "data/sonar.mv.db" >/dev/null ||
    fail "data archive should contain data/sonar.mv.db"
if printf '%s\\n' "$listing" | grep -E '^data/(web|es9)(/|$)' >/dev/null; then
    fail "data archive should exclude data/web and data/es9"
fi
''',
    "config_load.default": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
seed_container cquality stopped
out="$("$CQUALITY" config load "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
for d in conf extensions data; do
    assert_log_contains "docker cp $root/default/$d.tar.gz cquality:/opt/sonarqube"
    assert_file_exists "$MOCK_CONTAINER_DIR/opt/sonarqube/$d.tar.gz"
done
assert_file_exists "$MOCK_CONTAINER_DIR/opt/sonarqube/run.tar.gz"
''',
    "config_load.missing_image": '''setup_env
root="$TEST_DIR/images"; mkdir -p "$root/default"
seed_container cquality stopped
out="$("$CQUALITY" config load "$root" 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "missing archive"
assert_file_missing "$MOCK_CONTAINER_DIR/opt/sonarqube/conf.tar.gz"
''',
    "config_list.default": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default; make_image_root "$root" hotspot
out="$("$CQUALITY" config list "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "default"
assert_contains "$out" "hotspot"
''',
    "config_list.empty": '''setup_env
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config list "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "no configurations found"
''',
    "config_remove.default": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" config remove "$root" default --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed configuration 'default'"
assert_file_missing "$root/default"
''',
    "config_remove.missing": '''setup_env
root="$TEST_DIR/images"; mkdir -p "$root"
out="$("$CQUALITY" config remove "$root" missing --force 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "CONFIG_NAME 'missing' not found"
''',
    "config_remove.no_force_aborts": '''setup_env
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$CQUALITY" config remove "$root" default 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "without --force"
assert_file_exists "$root/default/conf.tar.gz"
''',
    "install_uninstall.install_default_user": '''setup_env
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
[ -L "$HOME/.local/bin/cquality" ] || fail "cquality should be a symlink on PATH"
[ -x "$HOME/.local/lib/cquality/bin/cquality.sh" ] || fail "cquality.sh not installed"
[ -x "$HOME/.local/lib/cquality/bin/cquality-uninstall.sh" ] || fail "uninstaller payload not installed"
[ -d "$HOME/.local/lib/cquality/commands" ] || fail "commands not installed"
[ -f "$HOME/.local/lib/cquality/docker/run.tar.gz" ] || fail "docker/run.tar.gz not installed"
[ -f "$HOME/.local/lib/cquality/VERSION" ] || fail "VERSION not installed"
[ -L "$HOME/.local/bin/cquality-uninstall" ] || fail "uninstaller should be a symlink"
assert_contains "$out" "installed cquality to"
assert_contains "$out" "installed uninstaller to"
assert_eq "$(stat -c %a "$HOME/.local/lib/cquality/bin/cquality.sh")" "755" "command mode"
assert_eq "$(stat -c %a "$HOME/.local/lib/cquality/commands/start.sh")" "755" "command script mode"
''',
    "install_uninstall.install_docker_missing": '''export DOCKER_ABSENT=1
setup_env
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "warning: docker not found"
[ -x "$HOME/.local/bin/cquality" ] || fail "cquality should still be installed"
''',
    "install_uninstall.install_bin_not_writable": '''setup_env
mkdir -p "$HOME/.local/bin"
chmod 555 "$HOME/.local/bin"
if [ "$(id -u)" = "0" ]; then skip "root bypasses permission bits"; fi
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "is not writable"
[ ! -e "$HOME/.local/lib/cquality" ] || fail "nothing should be installed"
''',
    "install_uninstall.install_lib_parent_not_writable": '''setup_env
mkdir -p "$HOME/.local/lib"
chmod 555 "$HOME/.local/lib"
if [ "$(id -u)" = "0" ]; then skip "root bypasses permission bits"; fi
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "is not writable"
[ ! -e "$HOME/.local/lib/cquality" ] || fail "nothing should be installed"
''',
    "install_uninstall.install_system_requires_root": '''setup_env
if [ "$(id -u)" = "0" ]; then skip "already root"; fi
out="$("$INSTALL_SH" --system 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "requires root"
''',
    "install_uninstall.install_replaces_existing": '''setup_env
"$INSTALL_SH" >/dev/null
echo marker > "$HOME/.local/lib/cquality/marker"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "existing cquality installation found; replacing it"
assert_file_missing "$HOME/.local/lib/cquality/marker"
[ -x "$HOME/.local/bin/cquality" ] || fail "cquality should be reinstalled"
''',
    "install_uninstall.install_adds_path_to_rc": '''setup_env
printf '# user rc\\n' > "$HOME/.bashrc"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "not in PATH"
assert_contains "$out" "added $HOME/.local/bin to PATH in $HOME/.bashrc"
grep -qF "$HOME/.local/bin" "$HOME/.bashrc" || fail "PATH not added to .bashrc"
''',
    "install_uninstall.install_path_already_present": '''setup_env
export PATH="$HOME/.local/bin:$PATH"
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
case "$out" in
    *"not in PATH"*) fail "should not warn when bin dir is already in PATH" ;;
esac
assert_file_missing "$HOME/.bashrc"
''',
    "install_uninstall.install_zsh_rc": '''setup_env
export SHELL=/usr/bin/zsh
out="$("$INSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_file_exists "$HOME/.zshrc"
grep -qF "$HOME/.local/bin" "$HOME/.zshrc" || fail "PATH not added to .zshrc"
''',
    "install_uninstall.uninstall_default_user": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed cquality from"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/bin/cquality-uninstall"
assert_file_missing "$HOME/.local/lib/cquality"
''',
    "install_uninstall.uninstall_system_requires_root": '''setup_env
if [ "$(id -u)" = "0" ]; then skip "already root"; fi
out="$("$UNINSTALL_SH" --system 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "requires root"
''',
    "install_uninstall.uninstall_idempotent": '''setup_env
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed cquality from"
''',
    "install_uninstall.uninstall_dry_run": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$UNINSTALL_SH" --dry-run 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "would remove"
assert_file_exists "$HOME/.local/bin/cquality"
assert_file_exists "$HOME/.local/lib/cquality"
''',
    "install_uninstall.uninstall_no_force_aborts": '''setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality running
out="$("$UNINSTALL_SH" 2>&1)"; code=$?
assert_eq "$code" "1" "exit code"
assert_contains "$out" "without --force"
assert_file_exists "$HOME/.local/bin/cquality"
assert_file_exists "$HOME/.local/lib/cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container should be untouched"
''',
    "install_uninstall.uninstall_removes_container": '''setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality running
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed container cquality"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/lib/cquality"
grep -q '^cquality:' "$MOCK_STATE" && fail "container should be removed"
''',
    "install_uninstall.uninstall_keep_data": '''setup_env
"$INSTALL_SH" >/dev/null
seed_container cquality running
out="$("$UNINSTALL_SH" --keep-data --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "kept container cquality"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/lib/cquality"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container should be kept"
''',
    "install_uninstall.roundtrip": '''setup_env
"$INSTALL_SH" >/dev/null
echo keep > "$HOME/.local/bin/keep-me"
out="$("$UNINSTALL_SH" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/bin/cquality-uninstall"
assert_file_missing "$HOME/.local/lib/cquality"
assert_file_exists "$HOME/.local/bin/keep-me"
''',
    "install_uninstall.installed_version": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
''',
    "install_uninstall.installed_factory": '''setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/cquality" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "install_uninstall.installed_new": '''setup_env
"$INSTALL_SH" >/dev/null
root="$TEST_DIR/images"; make_image_root "$root" default
out="$("$HOME/.local/bin/cquality" new "$root" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker cp $HOME/.local/lib/cquality/docker/run.tar.gz cquality:/opt/sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"
''',
    "install_uninstall.installed_uninstaller": '''setup_env
"$INSTALL_SH" >/dev/null
[ -L "$HOME/.local/bin/cquality-uninstall" ] || fail "uninstaller should be a symlink"
[ -x "$HOME/.local/lib/cquality/bin/cquality-uninstall.sh" ] || fail "uninstaller payload not installed"
help_out="$("$HOME/.local/bin/cquality-uninstall" --help 2>&1)"
assert_contains "$help_out" "Usage: cquality-uninstall"
out="$("$HOME/.local/bin/cquality-uninstall" --force 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "removed cquality from"
assert_file_missing "$HOME/.local/bin/cquality"
assert_file_missing "$HOME/.local/lib/cquality"
''',
    "runtime.missing_archive": '''setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
mkdir -p "$runtime/conf" "$runtime/extensions" "$runtime/data" "$runtime/bin"
echo old > "$runtime/conf/old.txt"
printf '#!/bin/bash\\necho FAKE_SONAR\\n' > "$runtime/bin/run.sh"
chmod +x "$runtime/bin/run.sh"
for d in extensions data; do
    tar -czf "$runtime/$d.tar.gz" -C "$runtime" "$d"
done
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
[ "$code" -ne 0 ] || fail "expected non-zero exit code"
assert_contains "$out" "missing conf.tar.gz"
assert_file_exists "$runtime/conf/old.txt"
''',
    "runtime.replaces_hidden_files": '''setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
mkdir -p "$runtime/bin"
printf '#!/bin/bash\\necho FAKE_SONAR\\n' > "$runtime/bin/run.sh"
chmod +x "$runtime/bin/run.sh"
src="$TEST_DIR/runtime-src"
for d in conf extensions data; do
    mkdir -p "$src/$d" "$runtime/$d"
    echo new > "$src/$d/new.txt"
    echo hidden > "$src/$d/.hidden"
    tar -czf "$runtime/$d.tar.gz" -C "$src" "$d"
    echo old > "$runtime/$d/old.txt"
    echo oldhidden > "$runtime/$d/.oldhidden"
done
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "FAKE_SONAR"
for d in conf extensions data; do
    assert_file_exists "$runtime/$d/new.txt"
    assert_file_exists "$runtime/$d/.hidden"
    assert_file_missing "$runtime/$d/old.txt"
    assert_file_missing "$runtime/$d/.oldhidden"
done
''',
    "runtime.read_only_image": '''setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
src="$TEST_DIR/runtime-src"
for d in conf extensions data; do
    mkdir -p "$src/$d" "$runtime/$d"
    echo new > "$src/$d/new.txt"
    echo hidden > "$src/$d/.hidden"
    tar -czf "$runtime/$d.tar.gz" -C "$src" "$d"
    echo old > "$runtime/$d/old.txt"
    echo oldhidden > "$runtime/$d/.oldhidden"
    chmod 550 "$runtime/$d"
done
mkdir -p "$runtime/docker"
printf '#!/bin/bash\\necho FAKE_ENTRYPOINT\\n' > "$runtime/docker/entrypoint.sh"
chmod +x "$runtime/docker/entrypoint.sh"
chmod 550 "$runtime"
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "FAKE_ENTRYPOINT"
for d in conf extensions data; do
    assert_file_exists "$runtime/$d/new.txt"
    assert_file_exists "$runtime/$d/.hidden"
    assert_file_missing "$runtime/$d/old.txt"
    assert_file_missing "$runtime/$d/.oldhidden"
done
''',
    "runtime.flat_archive": '''setup_env
runtime="$TEST_DIR/runtime-run"
mkdir -p "$runtime"
tar -xzf "$PROJECT_DIR/src/docker/run.tar.gz" -C "$runtime"
mkdir -p "$runtime/bin"
printf '#!/bin/bash\\necho FAKE_SONAR\\n' > "$runtime/bin/run.sh"
chmod +x "$runtime/bin/run.sh"
src="$TEST_DIR/runtime-src"
for d in conf extensions data; do
    mkdir -p "$src/$d" "$runtime/$d"
    echo new > "$src/$d/new.txt"
    echo hidden > "$src/$d/.hidden"
    tar -czf "$runtime/$d.tar.gz" -C "$src/$d" .
    echo old > "$runtime/$d/old.txt"
done
out="$(cd "$runtime" && ./run.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "FAKE_SONAR"
for d in conf extensions data; do
    assert_file_exists "$runtime/$d/new.txt"
    assert_file_exists "$runtime/$d/.hidden"
    assert_file_missing "$runtime/$d/old.txt"
    assert_file_missing "$runtime/$d/payload"
done
[ -z "$(find "$runtime" -maxdepth 1 -name '.conf*' -o -name '.extensions*' -o -name '.data*')" ] || fail "temporary directories not removed"
''',
    "distribution.reproducible_archive": '''setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
sum1="$(sha256sum "$archive" | cut -d' ' -f1)"
build_project_copy >/dev/null
archive="$(built_archive)"
sum2="$(sha256sum "$archive" | cut -d' ' -f1)"
assert_eq "$sum1" "$sum2" "archive checksum"
''',
    "distribution.build_archive": '''setup_env
stage_project_copy
out="$(build_project_copy 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
archive="$(built_archive)"
[[ -n "$archive" ]] || fail "no archive was built"
assert_eq "$(basename "$archive")" "cquality-1.0.0.tar.gz" "archive name"
versioned_installer="${archive%.tar.gz}-install.sh"
[[ -x "$versioned_installer" ]] || fail "versioned installer should be executable"
latest_installer="$STAGED_PROJECT/dist/cquality-install.sh"
[[ -L "$latest_installer" ]] || fail "versionless installer should be a symlink"
assert_eq "$(readlink "$latest_installer")" "$(basename "$versioned_installer")" "versionless installer target"
[[ -x "$latest_installer" ]] || fail "versionless installer should resolve to the versioned installer"
assert_contains "$out" "built "
''',
    "distribution.archive_layout": '''setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
for member in \\
    bin/cquality.sh bin/cquality-uninstall.sh bin/common.sh bin/config.sh \\
    commands/start-new.sh commands/start-factory.sh commands/start.sh \\
    commands/stop.sh commands/copy-to-container.sh commands/copy-from-container.sh \\
    commands/archive-config.sh \\
    commands/config.sh commands/config-save.sh commands/config-load.sh \\
    commands/config-list.sh commands/config-remove.sh \\
    commands/restart.sh commands/status.sh commands/logs.sh commands/list.sh \\
    docker/run.tar.gz VERSION install.sh uninstall.sh; do
    assert_archive_contains "$archive" "$member"
done
case "$(tar -tvzf "$archive" bin/cquality.sh)" in
    *"-rwxr-xr-x"*) ;;
    *) fail "cquality.sh should be executable in the archive" ;;
esac
''',
    "distribution.extracted_install": '''setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
mkdir -p "$TEST_DIR/extract"
tar -xzf "$archive" -C "$TEST_DIR/extract"
out="$(cd "$TEST_DIR/extract" && ./install.sh 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed cquality to"
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
''',
    "distribution.self_contained_install": '''setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
mkdir -p "$TEST_DIR/solo"
cp "$installer" "$TEST_DIR/solo/"
out="$(cd "$TEST_DIR/solo" && ./"$(basename "$installer")" 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed cquality to"
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
''',
    "distribution.piped_install": '''setup_env
stage_project_copy
build_project_copy >/dev/null
archive="$(built_archive)"
installer="${archive%.tar.gz}-install.sh"
[ -x "$installer" ] || fail "build.sh should produce an executable installer"
out="$(cat "$installer" | bash 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "installed cquality to"
out="$("$HOME/.local/bin/cquality" --version 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_contains "$out" "1.0.0"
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
    if path in OVERRIDES:
        body = OVERRIDES[path]
    else:
        cmd = cmd_subst(node.get('command', ''))
        body = f'''setup_env
out="$({cmd} 2>&1)"; code=$?
{code_check(expect)}
{literal_checks(expect)}
'''
    script = f'''#!/usr/bin/env bash
# Case:   {path}
# Command: {node.get("command", "(see body)")}
# Context: {node.get("context", "")}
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
