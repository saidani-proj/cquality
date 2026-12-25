#!/usr/bin/env bash
# Case:   workflow.wait_for_up
# Command: (see body)
# Context: the status endpoint fails, reports STARTING, then UP
# Expect:  waits for UP before running qstatus with the user token
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
setup_env
cat >"$TEST_DIR/mock-bin/curl" <<'EOF'
#!/usr/bin/env bash
count_file="${MOCK_CURL_COUNT:?}"
count=0
[ -f "$count_file" ] && count="$(cat "$count_file")"
count=$((count + 1))
printf '%s\n' "$count" >"$count_file"
if [ "$count" -eq 1 ]; then
    exit 7
fi
if [ "$count" -eq 2 ]; then
    printf '{"status":"STARTING"}\n'
    exit 0
fi
printf '{"status":"UP"}\n'
EOF
cat >"$TEST_DIR/mock-bin/sleep" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"${MOCK_SLEEP_LOG:?}"
EOF
cat >"$TEST_DIR/mock-bin/qstatus" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"${MOCK_QSTATUS_LOG:?}"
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

echo "ok: workflow.wait_for_up"
