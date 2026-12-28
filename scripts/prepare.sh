#!/usr/bin/env bash

DEFAULT_NOZZLE_VERSION=3.0.0

NOZZLE_VERSION=${NOZZLE_VERSION:-$DEFAULT_NOZZLE_VERSION}

# Set NOZZLE_VERSION to `local` in order to use the current files on disk
# Useful for quick development iteration, no need to push to remote, just edit files on disk
if [ $NOZZLE_VERSION != "local" ]; then
  set -e
# Init and update the git submodule
  git submodule update --init --recursive
  # Checkout the version tag
  # TEMP (release 90): nozzle 3.0.0 needs Go 1.26, and CI egress blocks Go's
  # automatic toolchain download (sum.golang.org). Use Go from the committed
  # blob instead. No-op once the blob file is removed from git.
  GO_TARBALL="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/blobs/golang/go1.26.12.linux-amd64.tar.gz"
  if [ "$(uname -s)" = "Linux" ] && [ -f "$GO_TARBALL" ]; then
    GO_LOCAL=/tmp/go1.26.12
    if [ ! -x "$GO_LOCAL/bin/go" ]; then
      mkdir -p "$GO_LOCAL" && tar -xzf "$GO_TARBALL" -C "$GO_LOCAL" --strip-components=1
    fi
    export GOROOT="$GO_LOCAL" PATH="$GO_LOCAL/bin:$PATH" GOTOOLCHAIN=local
  fi
  pushd src/datadog-firehose-nozzle
    git fetch --tags
    git checkout -f $NOZZLE_VERSION
    go mod vendor
  popd
  set +e
fi

rm -rf src/datadog-firehose-nozzle/pkg
