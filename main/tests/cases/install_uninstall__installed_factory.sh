#!/usr/bin/env bash
# Case:   install_uninstall.installed_factory
# Command: (see body)
# Context: 
# Expect:  installed copy resolves commands/ and drives docker
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
"$INSTALL_SH" >/dev/null
out="$("$HOME/.local/bin/cquality" factory 2>&1)"; code=$?
assert_eq "$code" "0" "exit code"
assert_log_contains "docker run --name cquality -d -p 9000:9000 sonarqube"
grep -q '^cquality:running' "$MOCK_STATE" || fail "container not running"

echo "ok: install_uninstall.installed_factory"
