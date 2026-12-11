#!/bin/sh

# Node is required by some packages installed by Mason on Neovim
NODE_VERSION=v24.13.0
case "${TARGETARCH:?TARGETARCH must be set by Docker BuildKit}" in
  amd64) ARCH=x64 ;;
  arm64) ARCH=arm64 ;;
  *)
    echo "Unsupported target architecture '$TARGETARCH' for Node.js" >&2
    exit 1
    ;;
esac

echo "Setting-Up Node.js... (${NODE_VERSION})"

# See: https://nodejs.org/en/download/prebuilt-binaries/current
echo "Downloading Node.js prebuilt binaries..."
curl -fsSLO "https://nodejs.org/dist/${NODE_VERSION}/node-${NODE_VERSION}-linux-${ARCH}.tar.xz"

echo "Extracting Node.js..."
tar -xJf "node-${NODE_VERSION}-linux-${ARCH}.tar.xz" -C /usr/local --strip-components=1 --no-same-owner

echo "Removing Node.js downloaded binaries..."
rm "node-${NODE_VERSION}-linux-${ARCH}.tar.xz"
