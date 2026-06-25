#!/usr/bin/env nix-shell
#!nix-shell -p curl jq nix-prefetch -i bash

set -euo pipefail
cd "$(dirname "$0")"

# compare the packaged version with github's newest rust release
current=$(sed -n 's/^  version ? "\(.*\)",$/\1/p' package.nix)
latest=$(curl -s https://api.github.com/repos/openai/codex/releases/latest | jq -r '.tag_name')
version="${latest#rust-v}"

[ "$version" = "$current" ] && echo "codex is already at $version" && exit 0

url="https://github.com/openai/codex/releases/download/$latest/codex-x86_64-unknown-linux-musl.tar.gz"
# nix wants a content hash before it will accept the new download
hash=$(nix-prefetch-url "$url")
sri=$(nix hash to-sri --type sha256 "$hash")

sed -i "s/^  version ? \".*\",$/  version ? \"$version\",/" package.nix
sed -i "s|^  hash ? \".*\",$|  hash ? \"$sri\",|" package.nix
echo "updated codex to $version"
