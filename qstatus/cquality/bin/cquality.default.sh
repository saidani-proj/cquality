#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
cquality new --image sonarqube:26.12.0.136340-community "$here/../configs" --debug
