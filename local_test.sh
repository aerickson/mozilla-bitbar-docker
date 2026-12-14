#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$repo_dir"
. ./vars.sh

if (( $# > 1 )) || [[ $# == 1 && $1 != --keep ]]; then
    echo "Usage: $0 [--keep]" >&2
    exit 2
fi

# Keep the container available to InSpec without starting a Taskcluster worker.
container_id=$(docker run --detach --platform "$LINUX_PLAT" --user root \
    --entrypoint /bin/sleep "$DOCKER_IMAGE_NAME" infinity)

cleanup() {
    local status=$?
    if [[ "$keep" == --keep ]]; then
        printf 'Test container kept: %s\n' "$container_id"
    elif ! docker rm --force "$container_id" >/dev/null; then
        echo "Could not remove test container: $container_id" >&2
        if (( status == 0 )); then
            status=1
        fi
    fi
    exit "$status"
}

keep=${1:-}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

inspec_args=(exec image_tests -t "docker://$container_id")
if [[ "${CI:-}" == true ]]; then
    mkdir -p test-results
    inspec_args+=(--reporter cli junit2:test-results/results.xml)
fi
"${INSPEC:-inspec}" "${inspec_args[@]}"
