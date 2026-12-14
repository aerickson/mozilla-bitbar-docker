#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
. "$repo_dir/vars.sh"

if (( $# > 1 )); then
    echo "Usage: $0 [image]" >&2
    exit 2
fi
image=${1:-$DOCKER_IMAGE_NAME}

mounts=(-v "$repo_dir:/work")
if [[ -d "$repo_dir/tests" ]]; then
    mounts+=(-v "$repo_dir/tests:/tests")
fi
source_dir="$HOME/hg/mozilla-source"
if [[ -d "$source_dir" ]]; then
    mounts+=(-v "$source_dir:/source")
fi

exec docker run --rm -u root \
    "${mounts[@]}" \
    --platform "$LINUX_PLAT" \
    -e DEVICE_NAME='aje-test' \
    -e TC_WORKER_TYPE='gecko-t-ap-test-g5' \
    -e TC_WORKER_GROUP='bitbar' \
    -e TASKCLUSTER_CLIENT_ID='project/autophone/bitbar-x-test-g5' \
    -e TASKCLUSTER_ACCESS_TOKEN='not_a_real_secret' \
    -e gecko_t_ap_test_g5="NOT REAL // pragma: allowlist secret" \
    -e TESTDROID_APIKEY="NOT REAL 2 // pragma: allowlist secret" \
    -it --entrypoint /bin/bash "$image"
