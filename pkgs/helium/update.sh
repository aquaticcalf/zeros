#!/usr/bin/env nix-shell
#!nix-shell -p curl jq nix-prefetch -i bash

set -euo pipefail
cd "$(dirname "$0")"

# helium publishes an appimage, so i track its version and appimage hash
current=$(sed -n 's/^  version = "\(.*\)";/\1/p' package.nix)
latest=$(curl -s https://api.github.com/repos/imputnet/helium-linux/releases/latest | jq -r '.tag_name')
version="${latest#v}"

[ "$version" = "$current" ] && echo "helium is already at $version" && exit 0

url="https://github.com/imputnet/helium-linux/releases/download/$latest/helium-$version-x86_64.AppImage"
# prefetching gives nix the sri hash expected by fetchurl
hash=$(nix-prefetch-url "$url")
sri=$(nix hash to-sri --type sha256 "$hash")

sed -i "s/^  version = \".*\";/  version = \"$version\";/" package.nix
sed -i "s|^  hash = \".*\";|  hash = \"$sri\";|" package.nix
echo "updated helium to $version"
