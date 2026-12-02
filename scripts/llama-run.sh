#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
COMPOSE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

compose() {
  docker compose -f "$COMPOSE_DIR/docker-compose.yml" --profile llama "$@"
}

# Ensure the llama service is running
if ! compose ps --status running llama 2>/dev/null | grep -q llama; then
  echo "Starting the llama service..." >&2
  compose up -d llama 2>&1 | grep -v "Pulling\|Downloading" >&2
  # Wait for health check
  echo "Waiting for llama-server to be ready..." >&2
  compose exec -T llama sh -c 'until curl -fsS http://localhost:11434/health >/dev/null 2>&1; do sleep 1; done' 2>/dev/null
fi

# Pass all arguments through to the llama CLI inside the container. Without a
# terminal on stdin (a pipe, a script), run without one.
if [ -t 0 ]; then
  compose exec llama /app/llama "$@"
else
  compose exec -T llama /app/llama "$@"
fi
