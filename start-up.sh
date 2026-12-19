#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

if [ -z "$(docker compose ps -q codex-universal)" ]; then
    echo "Starting codex-universal container..."
    docker compose up -d
fi

if ! docker compose exec -T codex-universal sh -lc 'command -v codex >/dev/null 2>&1'; then
    echo "codex CLI not found in the container." >&2
    echo "Install it inside the container first, e.g.:" >&2
    echo "  docker compose exec codex-universal npm install -g @openai/codex" >&2
    exit 1
fi

exec docker compose exec -it codex-universal codex "$@"
