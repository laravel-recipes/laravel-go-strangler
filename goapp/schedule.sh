#!/usr/bin/env bash
# Runs the whole schedule, Go tasks and Laravel Classic's, every minute. This
# replaces Laravel Classic's `php artisan schedule:run` cron entry.
set -euo pipefail
cd "$(dirname "$0")"
export PHPRC="$PWD/php.ini"
export CLASSIC_APP_PATH="${CLASSIC_APP_PATH:-$(cd ../app && pwd)}"
exec ./app schedule:work
