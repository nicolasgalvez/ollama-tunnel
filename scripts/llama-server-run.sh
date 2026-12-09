#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# Resolve the same bind mount as the llama CLI, including Compose .env overrides.
cache_dir=$(docker compose -f "$project_dir/docker-compose.yml" --profile llama config --format json |
  python3 -c 'import json, sys
mounts = json.load(sys.stdin)["services"]["llama"]["volumes"]
print(next(m["source"] for m in mounts if m["target"] == "/hf" and m["type"] == "bind"))')

set -- ghcr.io/ggml-org/llama.cpp:server-cuda "$@"
if [ -t 0 ] && [ -t 1 ]; then
  set -- -t "$@"
fi

exec docker run --rm -i --gpus all --network host --no-healthcheck \
  -v "$cache_dir:/hf" -e HF_HOME=/hf -e HF_TOKEN \
  --entrypoint /app/llama-server "$@"
