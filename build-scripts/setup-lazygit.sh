#!/bin/sh

# See: https://github.com/jesseduffield/lazygit
echo "Setting-Up Lazygit..."

case "${TARGETARCH:?TARGETARCH must be set by Docker BuildKit}" in
  amd64) LAZYGIT_ARCH=x86_64 ;;
  arm64) LAZYGIT_ARCH=arm64 ;;
  *)
    echo "Unsupported target architecture '$TARGETARCH' for Lazygit" >&2
    exit 1
    ;;
esac

echo "Getting Lazygit latest version..."
LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')

echo "Downloading Lazygit for ${LAZYGIT_ARCH}..."
curl -Lo /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_${LAZYGIT_ARCH}.tar.gz"

echo "Extracting Lazygit..."
tar xf /tmp/lazygit.tar.gz --directory /tmp lazygit

echo "Moving Lazygit to /usr/local/bin..."
install /tmp/lazygit /usr/local/bin

echo "Removing Lazygit package..."
rm -rf /tmp/lazygit*
