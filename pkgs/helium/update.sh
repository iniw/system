#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gnused jq nix
# shellcheck shell=bash

set -euo pipefail

pkg_file="pkgs/helium/default.nix"
if [ ! -f "$pkg_file" ]; then
  pkg_file="pkgs/by-name/he/helium-bin/package.nix"
fi

current_version="${UPDATE_NIX_OLD_VERSION:-$(sed -nE 's/^[[:space:]]*version = "([^"]+)";/\1/p' "$pkg_file" | head -n1)}"

linux_version=$(curl -fsSL "https://api.github.com/repos/imputnet/helium-linux/releases/latest" | jq -r .tag_name)
macos_version=$(curl -fsSL "https://api.github.com/repos/imputnet/helium-macos/releases/latest" | jq -r .tag_name)

if [ "$linux_version" != "$macos_version" ]; then
  echo "Release versions differ (linux: $linux_version, macos: $macos_version); skipping update." >&2
  exit 1
fi

if [ "$linux_version" = "$current_version" ]; then
  exit 0
fi

declare -A urls=(
  [x86_64-linux]="https://github.com/imputnet/helium-linux/releases/download/$linux_version/helium-$linux_version-x86_64_linux.tar.xz"
  [aarch64-linux]="https://github.com/imputnet/helium-linux/releases/download/$linux_version/helium-$linux_version-arm64_linux.tar.xz"
  [x86_64-darwin]="https://github.com/imputnet/helium-macos/releases/download/$linux_version/helium_${linux_version}_x86_64-macos.dmg"
  [aarch64-darwin]="https://github.com/imputnet/helium-macos/releases/download/$linux_version/helium_${linux_version}_arm64-macos.dmg"
)

sed -i -E "s|^([[:space:]]*version = \")[^\"]+(\";)|\1$linux_version\2|" "$pkg_file"

for system in x86_64-linux aarch64-linux x86_64-darwin aarch64-darwin; do
  new_hash=$(nix store prefetch-file --json "${urls[$system]}" | jq -r .hash)
  sed -i -E "/^[[:space:]]*$system = \{/,/^[[:space:]]*\};/ s|([[:space:]]*hash = \")[^\"]+(\";)|\1$new_hash\2|" "$pkg_file"
done
