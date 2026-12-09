#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work_dir=$(pwd -P)

set -- --entrypoint /bin/sh llama -c '
  export LD_LIBRARY_PATH=/app${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
  exec /app/llama "$@"
' llama "$@"
if [ ! -t 0 ] || [ ! -t 1 ]; then
  set -- -T "$@"
fi

exec docker compose -f "$project_dir/docker-compose.yml" --profile llama run \
  --rm --no-deps -v "$work_dir:$work_dir:rw" -w "$work_dir" "$@"
