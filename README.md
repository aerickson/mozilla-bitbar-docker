# mozilla-bitbar-docker

[![CI](https://github.com/mozilla-platform-ops/mozilla-bitbar-docker/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/mozilla-platform-ops/mozilla-bitbar-docker/actions/workflows/ci.yml)

Definition for Mozilla Docker images used at Bitbar

This repository contains the definition for the Docker images used to
run Android Hardware based testing at Bitbar.com.

## Local validation

### Quick smoke test on Apple Silicon

Run `./local_smoke.sh` from a Mac with Docker Desktop. It builds the main
Dockerfile's `worker-runtime` stage for `linux/arm64` and checks Python and
Generic Worker startup offline with dummy credentials.
Use the GitHub Actions image tests for the full `linux/amd64` Bitbar build
and Android SDK checks.

### Build and test the full Bitbar image

Run the full build on a Linux amd64 Docker host or with working amd64
emulation. In a test checkout, prepare the same dummy inputs GitHub Actions
uses.

```bash
mkdir -p licenses
printf 'local-test\n' > version
printf '{}\n' > stackdriver_credentials.json
./local_build.sh
INSPEC=cinc-auditor ./local_test.sh
```

Install [Cinc Auditor](https://cinc.sh/docs/auditor/) to run the InSpec profiles.
Use `CI=true INSPEC=cinc-auditor ./local_test.sh` to also write the JUnit
report to `test-results/results.xml`. Add `--keep` to retain the test
container for inspection. Use `./local_build.sh --no-cache` to rebuild
without Docker's layer cache.

### Open a shell in an image

`./local_run.sh` opens a shell in the `devicepool` image. Pass an image
name or tag to inspect a different one, for example `./local_run.sh devicepool:prod`.

## Package an image for Bitbar

Accept the licenses in an Android SDK installation that matches the tools in
the Dockerfile. Copy the recorded agreements from its `android-sdk-linux/licenses`
directory into `licenses/` and place the Bitbar logging credentials in
`stackdriver_credentials.json`. Then create the archives.

```bash
./build.sh
```

The script writes the build timestamp to `version` and creates
`build/mozilla-docker-CCYYMMDDTHHMMSS.zip` and
`build/mozilla-docker-CCYYMMDDTHHMMSS-public.zip`. **Treat both archives as
private.** Both use the same inclusion list, which includes the license files
and `stackdriver_credentials.json`.

Execute the [mozilla-docker-build](https://mozilla.testdroid.com/#testing/projects/208991) mozilla bitbar project using the
`mozilla-docker-CCYYMMDDTHHMMSS.zip` file as the test file with
additional parameter `DOCKER_IMAGE_VERSION=CCYYMMDDTHHMMSS`.
