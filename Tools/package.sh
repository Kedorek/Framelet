#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)
name="Framelet-$version-macOS-arm64"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/disk"
cp -RX build/Framelet.app "$stage/disk/Framelet.app"
codesign --verify --strict "$stage/disk/Framelet.app"
ln -s /Applications "$stage/disk/Applications"
(cd "$stage/disk" && TZ=UTC zip -q -Xr "$stage/$name.zip" Framelet.app)
hdiutil create -volname Framelet -srcfolder "$stage/disk" -fs HFS+ -format UDZO "$stage/$name.dmg"
hdiutil verify "$stage/$name.dmg"
cd "$stage"
shasum -a 256 "$name.dmg" "$name.zip" > SHA256SUMS.txt
cp "$name.dmg" "$name.zip" SHA256SUMS.txt "$OLDPWD/build/"
