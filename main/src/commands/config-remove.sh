#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../bin/common.sh
source "$(dirname "$0")/../bin/common.sh"
# shellcheck source=../bin/config.sh
source "$(dirname "$0")/../bin/config.sh"

config_remove_cli "cquality config remove" "$@"
