#!/usr/bin/env bash
# Case:   workflow.wait_for_up_timeout
# Command: (see body)
# Context: the status endpoint never reports UP
# Expect:  fails after 60 attempts without running qstatus
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
cat >"$TEST_DIR/mock-bin/curl" <<'EOF'
#!/usr/bin/env bash
printf '{"status":"STARTING"}\n'
EOF
cat >"$TEST_DIR/mock-bin/sleep" <<'EOF'
#!/usr/bin/env bash
printf 'sleep\n' >>"${MOCK_SLEEP_LOG:?}"
EOF
cat >"$TEST_DIR/mock-bin/qstatus" <<'EOF'
#!/usr/bin/env bash
printf 'qstatus called\n' >>"${MOCK_QSTATUS_LOG:?}"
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

echo "ok: workflow.wait_for_up_timeout"
