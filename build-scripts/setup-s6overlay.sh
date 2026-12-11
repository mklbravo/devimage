#!/bin/sh

echo "Setting-Up s6-overlay..."

S6_OVERLAY_VERSION=3.1.6.0

echo "Determining s6-overlay architecture..."
case "${TARGETARCH:?TARGETARCH must be set by Docker BuildKit}" in
  amd64) S6_ARCH=x86_64 ;;
  arm64) S6_ARCH=aarch64 ;;
  *)
    echo "Unsupported target architecture '$TARGETARCH' for s6-overlay" >&2
    exit 1
    ;;
esac
echo "Determined s6-overlay architecture: $S6_ARCH"

# See: https://github.com/just-containers/s6-overlay#installation
echo "Installing s6-overlay (noarch)..."
curl -LO https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-noarch.tar.xz
tar -C / -Jxpf ./s6-overlay-noarch.tar.xz
rm ./s6-overlay-noarch.tar.xz

echo "Installing s6-overlay ($S6_ARCH)..."
curl -LO https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}/s6-overlay-${S6_ARCH}.tar.xz
tar -C / -Jxpf ./s6-overlay-${S6_ARCH}.tar.xz
rm ./s6-overlay-${S6_ARCH}.tar.xz
