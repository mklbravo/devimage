#!/bin/sh

echo "Setting-Up Neovim..."

echo "Checking system architecture..."
UNAME_OUT="$(uname)"
case "${TARGETARCH:?TARGETARCH must be set by Docker BuildKit}" in
  amd64) ARCH=x86_64 ;;
  arm64) ARCH=arm64 ;;
  *)
    echo "Unsupported target architecture '$TARGETARCH' for Neovim" >&2
    exit 1
    ;;
esac

case "$UNAME_OUT" in
Darwin)
  OS="macos"
  ;;
Linux)
  OS="linux"
  ;;
*)
  echo "Unsupported OS: $UNAME_OUT"
  exit 1
  ;;
esac

NVIM_RELEASE="nvim-${OS}-${ARCH}"
echo "Determined Neovim release: $NVIM_RELEASE"

echo "Downloading Neovim..."
curl -LO https://github.com/neovim/neovim/releases/latest/download/${NVIM_RELEASE}.tar.gz

echo "Extracting Neovim..."
tar -C /opt -xzf ${NVIM_RELEASE}.tar.gz

echo "Creating symbolic link for nvim..."
ln -s /opt/${NVIM_RELEASE}/bin/nvim /usr/bin/nvim

echo "Cloning Neovim configuration..."
git clone --depth 1 https://github.com/mklbravo/nvim-config.git ~/.config/nvim

echo "Install Lazy dependencies..."
nvim --headless +"Lazy install" +"qall"

echo "Update mason registries..."
nvim --headless +"MasonUpdate" +"qall"
