#!/usr/bin/env bash
# Runs the Go queue worker on the "go" queue of Laravel Classic's jobs table.
set -euo pipefail
cd "$(dirname "$0")"
export PHPRC="$PWD/php.ini"
export CLASSIC_APP_PATH="${CLASSIC_APP_PATH:-$(cd ../app && pwd)}"
exec ./app queue:work --sleep 1
