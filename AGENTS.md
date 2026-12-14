# Repository guidance

See [README.md](README.md) for build prerequisites and the [Android Build and Test Infrastructure runbook](https://mozilla-hub.atlassian.net/wiki/spaces/ROPS/pages/26477052/Android+Build+and+Test+Infrastructure) for Bitbar operations.

## Repo scope

This repo builds the `linux/amd64` worker image for Firefox CI tests on physical Android devices at Bitbar. The [mozilla-bitbar-devicepool repo](https://github.com/mozilla-platform-ops/mozilla-bitbar-devicepool) maps Taskcluster queues to Bitbar projects, device groups, and image versions. Check its `config/config.yml` for current mappings.

## Where to debug

- For image dependencies and Android SDK or ADB versions, start with [`Dockerfile`](Dockerfile).
- For worker startup, trace [`scripts/entrypoint.sh`](scripts/entrypoint.sh) through [`taskcluster/worker-runner-config.yml.template`](taskcluster/worker-runner-config.yml.template) and [`scripts/run_gw.py`](scripts/run_gw.py).
- For device connection, charging, and retry exit codes, start with [`taskcluster/script.py`](taskcluster/script.py).

## Local validation

GitHub Actions builds the `linux/amd64` image and runs the InSpec checks in [`image_tests/`](image_tests/) with Cinc Auditor. Prepare the build inputs shown in [`.github/workflows/ci.yml`](.github/workflows/ci.yml) and use a dummy `stackdriver_credentials.json` for local tests. Use `CI=true INSPEC=cinc-auditor ./local_test.sh` to report failures via the exit status and write the JUnit report.

## Bitbar rollout

1. Match the build ZIP timestamp to `DOCKER_IMAGE_VERSION` in the `mozilla-docker-build` project.
2. Verify the candidate on Bitbar test pools against the default image before changing the default.
3. Confirm the running image from `Dockerfile version` in the Taskcluster log or `DOCKER_IMAGE_VERSION` in `testdroid-console.log`.

See “Building and rolling out new Docker images” and “Testing New Docker Images on Bitbar” in the runbook for the full procedure.

**Treat both build ZIPs as private, including `-public.zip`.** [`build.sh`](build.sh) uses the same [`zipinclude.lst`](zipinclude.lst) for both archives. That list includes `licenses/*` and `stackdriver_credentials.json`. Fix the packaging and verify the archive contents before sharing a public ZIP.
