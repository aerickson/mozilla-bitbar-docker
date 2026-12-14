#!/usr/bin/env python3

# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this file,
# You can obtain one at http://mozilla.org/MPL/2.0/.

import json
import os
import tempfile
from pathlib import Path


TASKCLUSTER_DIR = Path("/builds/taskcluster")


def write_worker_config():
    config = {
        "rootURL": "https://firefox-ci-tc.services.mozilla.com",
        "clientId": get_envvar("TASKCLUSTER_CLIENT_ID"),
        "accessToken": get_envvar("TASKCLUSTER_ACCESS_TOKEN"),
        "provisionerId": "proj-autophone",
        "workerType": get_envvar("TC_WORKER_TYPE"),
        "workerGroup": get_envvar("TC_WORKER_GROUP"),
        "workerId": get_envvar("DEVICE_NAME"),
        "workerLocation": json.dumps({"cloud": "standalone"}),
        "ed25519SigningKeyLocation": get_envvar("ED25519_PRIVKEY"),
        "idleTimeoutSecs": 5400,
        "numberOfTasksToRun": 1,
        "publicIP": "127.0.0.1",
        "requiredDiskSpaceMegabytes": 6500,
        "disableReboots": True,
        "shutdownMachineOnIdle": False,
        "shutdownMachineOnInternalError": False,
        "livelogExecutable": "/usr/local/bin/livelog",
        "taskclusterProxyExecutable": "/usr/local/bin/taskcluster-proxy",
        "taskclusterProxyPort": 8099,
        "wstAudience": "firefoxcitc",
        "wstServerURL": "https://firefoxci-websocktunnel.services.mozilla.com/",
    }

    # NamedTemporaryFile creates the credential-bearing config with mode 0600.
    with tempfile.NamedTemporaryFile(mode="w", dir=TASKCLUSTER_DIR, delete=False) as config_file:
        try:
            json.dump(config, config_file, indent=2)
            config_file.close()
            os.replace(config_file.name, TASKCLUSTER_DIR / "generic-worker.config")
        finally:
            Path(config_file.name).unlink(missing_ok=True)


def dump_scriptvars():
    """
    Read the variables passed from the Docker host via the environment
    and create a json file /builds/taskcluster/scriptvars.json containing
    their values.

    The payload script will read this file and recreate the necessary
    environment

    This is necessary due to the fact that taskcluster-worker does not
    pass the environment variables in its environment to its payload
    script.

    """
    names = (
        "ANDROID_DEVICE",
        "DEVICE_IP",
        "DEVICE_NAME",
        "DEVICE_SERIAL",
        "DOCKER_IMAGE_VERSION",
        "HOME",
        "HOST_IP",
        "HOSTNAME",
        "PATH",
        "PYTHONIOENCODING",
        "TC_WORKER_GROUP",
        "TC_WORKER_TYPE",
        "TESTDROID_BUILD_ID",
        "TESTDROID_PROJECT_ID",
        "TESTDROID_RUN_ID",
        "USER",
    )
    variables = dict( (k, get_envvar(k)) for k in names )

    with open('/builds/taskcluster/scriptvars.env', 'w') as scriptvarsb:
        for item in variables:
            scriptvarsb.write("export %s=\"%s\"\n" % (item, variables[item]))

    with open('/builds/taskcluster/scriptvars.json', 'w') as scriptvars:
        scriptvars.write(json.dumps(variables))

# returns empty string if not defined
def get_envvar(name):
    if name in os.environ:
        return os.environ[name]
    return ''

def main():
    write_worker_config()
    dump_scriptvars()

if __name__ == "__main__":
    main()
