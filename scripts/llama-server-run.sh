#!/bin/sh
set -eu

cache_dir="${LLAMA_HF_HOME:-${HF_HOME:-$HOME/.cache/huggingface}}"
mkdir -p -- "$cache_dir"
cache_dir="$(cd -- "$cache_dir" && pwd)"

set -- ghcr.io/ggml-org/llama.cpp:server-cuda "$@"
if [ -t 0 ] && [ -t 1 ]; then
  set -- -t "$@"
fi

exec docker run --rm -i --gpus all --network host --no-healthcheck \
  -v "$cache_dir:/hf" -e HF_HOME=/hf -e HF_TOKEN \
  --entrypoint /app/llama-server "$@"
