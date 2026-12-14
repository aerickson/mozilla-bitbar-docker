#!/usr/bin/env bash

set -e
# set -x

#
# runs inspec tests
#

# source common vars
. ./vars.sh

CONTAINER_NAME="devicepool-inspec-testing"
# if container exists, stop and remove it
# ignore errors if container doesn't exist
if [ -n "$(docker ps -a -q -f name=$CONTAINER_NAME)" ]; then
    docker stop $CONTAINER_NAME || true
    docker rm $CONTAINER_NAME || true
fi

set -x
# The profile tests installed tools and files. Keep the container alive without
# starting a Taskcluster worker.
docker run \
    --name "$CONTAINER_NAME" \
    --platform="$LINUX_PLAT" \
    -u root \
    --entrypoint /bin/sleep \
    -d "$DOCKER_IMAGE_NAME" infinity
set +x

if [ "${CI:-}" = true ]; then
    mkdir -p test-results
    set -x
    "${INSPEC:-inspec}" exec image_tests -t "docker://$CONTAINER_NAME" --reporter cli junit2:test-results/results.xml
else
    set -x
    # Leave the test container available for local inspection.
    "${INSPEC:-inspec}" exec image_tests -t "docker://$CONTAINER_NAME" || true
fi

# # tear down
# docker stop $CONTAINER_NAME
# docker rm $CONTAINER_NAME
