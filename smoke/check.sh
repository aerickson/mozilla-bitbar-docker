#!/usr/bin/env bash
set -euo pipefail

python3 - <<'PY'
import sys

import google.cloud.logging
import mozdevice
import zstandard

assert sys.version_info[:2] == (3, 11), sys.version
assert zstandard.__version__ == "0.22.0", zstandard.__version__
print(f"Python {sys.version.split()[0]} and worker imports passed")
PY
pip3 --version | grep -F '(python 3.11)'
hg --version | grep -F 'version 7.2.6'
generic-worker --short-version

export DEVICE_NAME=smoke-device TC_WORKER_TYPE=smoke-pool TC_WORKER_GROUP=bitbar
export TASKCLUSTER_CLIENT_ID=smoke-client TASKCLUSTER_ACCESS_TOKEN=smoke-token
export PYTHONUNBUFFERED=1
entrypoint.sh >/tmp/bitbar-startup.log 2>&1 &
worker_pid=$!
trap 'kill "$worker_pid" 2>/dev/null || true' EXIT

startup_failed() {
    echo 'Generic Worker failed to start within the smoke test' >&2
    cat /tmp/bitbar-startup.log >&2
    exit 1
}

# Generic Worker creates this directory after validating the standalone config.
deadline=$((SECONDS + 15))
until [[ -d reservedArtifacts ]]; do
    kill -0 "$worker_pid" 2>/dev/null || startup_failed
    (( SECONDS < deadline )) || startup_failed
    sleep 0.1
done

python3 - <<'PY'
import json
import os
import stat
from pathlib import Path

taskcluster_dir = Path("/builds/taskcluster")
config_file = taskcluster_dir / "generic-worker.config"
config = json.loads(config_file.read_text())
assert stat.S_IMODE(config_file.stat().st_mode) == 0o600
assert config["workerId"] == os.environ["DEVICE_NAME"]
assert config["workerType"] == os.environ["TC_WORKER_TYPE"]
assert config["clientId"] == os.environ["TASKCLUSTER_CLIENT_ID"]
assert config["accessToken"] == os.environ["TASKCLUSTER_ACCESS_TOKEN"]
assert config["numberOfTasksToRun"] == 1
assert Path(config["ed25519SigningKeyLocation"]).stat().st_size > 0
scriptvars = json.loads((taskcluster_dir / "scriptvars.json").read_text())
assert "TASKCLUSTER_ACCESS_TOKEN" not in scriptvars
PY

kill -0 "$worker_pid" 2>/dev/null || startup_failed
echo 'Generic Worker accepted the generated config and started offline'
