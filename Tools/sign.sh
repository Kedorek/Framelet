#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
# A synced folder can attach Finder metadata that invalidates strict signing.
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -RX build/Framelet.app "$stage/"
codesign --force --sign - "$stage/Framelet.app"
codesign --verify --strict "$stage/Framelet.app"
ditto "$stage/Framelet.app" build/Framelet.app
