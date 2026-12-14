# mozilla-bitbar-docker

[![CI](https://github.com/mozilla-platform-ops/mozilla-bitbar-docker/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/mozilla-platform-ops/mozilla-bitbar-docker/actions/workflows/ci.yml)

Definition for Mozilla Docker images used at Bitbar

This repository contains the definition for the Docker images used to
run Android Hardware based testing at Bitbar.com.

## Building a Bitbar docker image test zip file

### Quick smoke test on Apple Silicon

Run `./local_smoke.sh` from a Mac with Docker Desktop. It builds the main
Dockerfile's `worker-runtime` stage for `linux/arm64` and checks Python and
Generic Worker startup offline with dummy credentials.
Use the GitHub Actions image tests for the full `linux/amd64` Bitbar build
and Android SDK checks.

### Accept Android Licenses

The use of the Android SDK and tools requires that the licenses must
be agreed to before they can be used. Your acceptance of the licenses
is recorded in files located in the android-sdk-linux/licenses
directory of your android sdk installation.

Perform a local install of the Android SDK, SDK Tools, Platform Tools
and Build tools matching the versions listed in the Dockerfile and
accept the licenses.

The license agreements are located in the android-sdk-linux/licenses
directory where you installed the Android SDK. Copy these license
files into the licenses directory. The license files will be built
into the final Docker image.

### Build new image test zip file

1. Build and test the image.

Install [Cinc Auditor](https://cinc.sh/docs/auditor/) to run the InSpec profiles.
GitHub Actions builds the amd64 image with placeholder inputs and uploads the test report.

```bash
# build the docker image
docker build --platform=linux/amd64 -t devicepool .

# run tests against an instance of the image
INSPEC=cinc-auditor ./local_test.sh
```

2. Create the zip file containing the test zip file to be used.

``` bash
./build.sh
```

This will create the following files in the in the `build`
sub-directory of the repository's directory:

* version
* mozilla-docker-CCYYMMDDTHHMMSS.zip
* mozilla-docker-CCYYMMDDTHHMMSS-public.zip

where CCYYMMDDTHHMMSS is the datetime at the time the command was
executed.

`version` contains the datetime the zip file was created.

`mozilla-docker-CCYYMMDDTHHMMSS.zip` contains the contents of the
repository required for the Bitbar mozilla-docker-build project to
create the Docker image including the license files. This file must
**not** be shared publicly.

`mozilla-docker-CCYYMMDDTHHMMSS-public.zip` contains everything in the
`mozilla-docker-CCYYMMDDTHHMMSS.zip` file **without** the license
files. This file **can be** shared publicly.

Execute the [mozilla-docker-build](https://mozilla.testdroid.com/#testing/projects/208991) mozilla bitbar project using the
`mozilla-docker-CCYYMMDDTHHMMSS.zip` file as the test file with
additional parameter `DOCKER_IMAGE_VERSION=CCYYMMDDTHHMMSS`.
