#!/usr/bin/env nix-shell
#!nix-shell -p curl jq nix-prefetch -i bash

set -euo pipefail
cd "$(dirname "$0")"

# this script updates the x86_64 release used by the selected host
current=$(sed -n 's/^  version ? "\(.*\)",$/\1/p' package.nix)
version=$(curl -s https://api.github.com/repos/google-antigravity/antigravity-cli/releases/latest | jq -r '.tag_name')

[ "$version" = "$current" ] && echo "antigravity is already at $version" && exit 0

url="https://github.com/google-antigravity/antigravity-cli/releases/download/$version/agy_cli_linux_x64.tar.gz"
# fetch first so a bad url cannot leave package.nix half updated
hash=$(nix-prefetch-url "$url")
sri=$(nix hash to-sri --type sha256 "$hash")

sed -i "s/^  version ? \".*\",$/  version ? \"$version\",/" package.nix
sed -i "s|^  hash ? \".*\",$|  hash ? \"$sri\",|" package.nix
echo "updated antigravity to $version"
