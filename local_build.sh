#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$repo_dir"
. ./vars.sh

if (( $# > 1 )) || [[ $# == 1 && $1 != --no-cache ]]; then
    echo "Usage: $0 [--no-cache]" >&2
    exit 2
fi

missing_input=0
for file in version stackdriver_credentials.json; do
    if [[ ! -f "$file" ]]; then
        echo "Missing build input: $file" >&2
        missing_input=1
    fi
done
if [[ ! -d licenses ]]; then
    echo "Missing build input: licenses/" >&2
    missing_input=1
fi
if (( missing_input )); then
    echo "See README.md for build inputs." >&2
    exit 1
fi

build_args=(--platform "$LINUX_PLAT" --tag "$DOCKER_IMAGE_NAME")
if [[ "${1:-}" == --no-cache ]]; then
    build_args+=(--no-cache)
fi

# Reuse a local Polipo proxy when one is already listening.
if command -v nc >/dev/null && nc -z localhost 8123 2>/dev/null; then
    proxy=http://host.docker.internal:8123
    build_args+=(--build-arg "http_proxy=$proxy" --build-arg "https_proxy=$proxy")
fi

exec docker build "${build_args[@]}" .
