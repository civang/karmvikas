#!/usr/bin/env bash
# Run Karmvikas HR natively on macOS (after ./scripts/setup_mac.sh).
#
#   ./scripts/run_mac.sh                # start the dev server (http://localhost:5001)
#   ./scripts/run_mac.sh create-admin   # create the first admin account
#   ./scripts/run_mac.sh test           # run pytest against the test database
#   ./scripts/run_mac.sh flask <args>   # any other flask command, e.g. "db migrate"
set -euo pipefail
BACKEND="$(cd "$(dirname "$0")/../backend" && pwd)"
cd "$BACKEND"

if [ ! -x .venv/bin/python ] || [ ! -f .env ]; then
  echo "Run ./scripts/setup_mac.sh first." >&2
  exit 1
fi

set -a; . ./.env; set +a
PORT="${KARMVIKAS_PORT:-5001}"

# Make sure the background services are up (no-op if already running).
brew services start postgresql@16 >/dev/null 2>&1 || true
brew services start redis >/dev/null 2>&1 || true

case "${1:-run}" in
  run)
    .venv/bin/flask --app wsgi db upgrade
    echo "Karmvikas HR -> http://localhost:$PORT/login"
    exec .venv/bin/flask --app wsgi run --host 127.0.0.1 --port "$PORT" --debug ;;
  create-admin)
    shift; exec .venv/bin/flask --app wsgi create-admin "$@" ;;
  test)
    shift; FLASK_ENV=testing exec .venv/bin/python -m pytest "$@" ;;
  flask)
    shift; exec .venv/bin/flask --app wsgi "$@" ;;
  *)
    echo "Usage: ./scripts/run_mac.sh [run|create-admin|test|flask <args>]" >&2
    exit 1 ;;
esac
