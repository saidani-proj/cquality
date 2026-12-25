#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "$0")/../.." && pwd)"
sonar_url="${SONAR_URL:-http://localhost:9000}"
sonar_token="${SONAR_USER_TOKEN:?SONAR_USER_TOKEN is required}"
sonar_analysis_token="${SONAR_ANALYSIS_TOKEN:?SONAR_ANALYSIS_TOKEN is required}"

qstatus -c --sleep 10000 --url "$sonar_url" --token "$sonar_token"
(
    cd "$project_root/app"
    ./mvnw -B jacoco:prepare-agent test sonar:sonar -Dsonar.host.url="$sonar_url" -Dsonar.token="$sonar_analysis_token"
)
qstatus -r --path "$project_root/app/target/sonarqube-issues.html" --url "$sonar_url" \
    --project:org.qstatus:qstatus "$project_root/app" --token "$sonar_token"
