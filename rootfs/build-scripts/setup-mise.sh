#!/bin/sh

echo "Setting-Up mise..."

installer=$(mktemp)
trap 'rm -f "$installer"' EXIT

curl -fsSL https://mise.run -o "$installer"
MISE_INSTALL_PATH=/usr/local/bin/mise sh "$installer"
