#!/usr/bin/env bash
# Serves the app; PORT defaults to 8000. CLASSIC_APP_PATH is the Laravel PHP
# app to serve for the routes Go hasn't claimed.
set -euo pipefail
cd "$(dirname "$0")"
export PHPRC="$PWD/php.ini"
export CLASSIC_APP_PATH="${CLASSIC_APP_PATH:-$(cd ../app && pwd)}"
exec ./app serve --host 0.0.0.0 --port "${PORT:-8000}"
