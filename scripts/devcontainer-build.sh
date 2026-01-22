#!/usr/bin/env bash
# devcontainer-build.sh
# Builds a Bazel target inside a specified devcontainer.
#
# Usage:
#   ./devcontainer-build.sh [CONTAINER_NAME] [BAZEL_TARGET]
#
# If CONTAINER_NAME is omitted, the script will use the default container defined by `devcontainer up`.
# If BAZEL_TARGET is omitted, it defaults to //...:all (build all targets).

set -euo pipefail

# Default values
DEFAULT_CONTAINER=""
DEFAULT_BAZEL_TARGET=//...:all

CONTAINER=${1:-$DEFAULT_CONTAINER}
TARGET=${2:-$DEFAULT_BAZEL_TARGET}

# Start the devcontainer if it's not already running.
# `devcontainer up` will start it and leave it running.
echo "Starting devcontainer '$CONTAINER' (if not already running)..."
# If a specific container name is provided, use --name; otherwise omit.
if [[ -z "$CONTAINER" ]]; then
  devcontainer up --workspace-folder .
else
  devcontainer up --workspace-folder . --name "$CONTAINER"
fi

# Wait briefly for the container to be fully ready.
echo "Waiting for devcontainer to be ready..."
sleep 2

# Run Bazel build inside the container.
# Using `devcontainer exec` to run bash inside the container.
echo "Running 'bazel build $TARGET' in devcontainer '$CONTAINER'..."
if [[ -z "$CONTAINER" ]]; then
  devcontainer exec -t bash -c "bazel build $TARGET"
else
  devcontainer exec -t "$CONTAINER" bash -c "bazel build $TARGET"
fi

echo "Build completed."
