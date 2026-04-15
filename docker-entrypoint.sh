#!/bin/sh
set -eu

if [ -z "${TELEGRAM_BOT_TOKEN:-}" ]; then
    echo "TELEGRAM_BOT_TOKEN is empty. Fill it in .env before starting the bot container."
    exit 1
fi

if [ "${USE_DATABASE:-false}" = "true" ] && [ -n "${DATABASE_URL:-}" ]; then
    python - <<'PY'
import os
import sys
import time

import psycopg2
from psycopg2 import OperationalError

dsn = os.environ["DATABASE_URL"]

for attempt in range(1, 31):
    try:
        connection = psycopg2.connect(dsn)
        connection.close()
        print("PostgreSQL is ready.")
        break
    except OperationalError as exc:
        print(f"Waiting for PostgreSQL ({attempt}/30): {exc}")
        time.sleep(2)
else:
    print("PostgreSQL did not become ready in time.", file=sys.stderr)
    sys.exit(1)
PY
fi

exec "$@"
