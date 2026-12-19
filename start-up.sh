#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

if [ -z "$(docker compose ps -q codex-universal)" ]; then
    echo "Starting codex-universal container..."
    docker compose up -d
fi

exec docker compose exec -it codex-universal bash -lc "codex" "$@"
