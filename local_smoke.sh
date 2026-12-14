#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
image=mozilla-bitbar-docker:arm64-smoke

# Send only the files used by the smoke image.
tar -C "$repo_dir" -cf - \
    Dockerfile .bashrc scripts/entrypoint.sh scripts/entrypoint.py scripts/run_gw.py |
    docker build --platform linux/arm64 --target worker-runtime --tag "$image" -

docker run --rm --interactive --network none --platform linux/arm64 "$image" \
    bash -s < "$repo_dir/smoke/check.sh"
