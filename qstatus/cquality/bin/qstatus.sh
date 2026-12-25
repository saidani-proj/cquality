#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "$0")/../.." && pwd)"
sonar_url="${SONAR_URL:-http://localhost:9000}"

qstatus -c --sleep 10000 --url "$sonar_url" --token squ_35868a6b6f9de9b07c7b2659881ca1a94434a119
(
    cd "$project_root/app"
    ./mvnw -B jacoco:prepare-agent test sonar:sonar -Dsonar.host.url="$sonar_url" -Dsonar.token=sqa_f1a4114373ce5ca162cd0f6adabbb8a78efe0269
)
qstatus -r --path "$project_root/app/target/sonarqube-issues.html" --url "$sonar_url" \
    --project:org.qstatus:qstatus "$project_root/app" --token squ_35868a6b6f9de9b07c7b2659881ca1a94434a119
