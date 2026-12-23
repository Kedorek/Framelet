# Contributing to Framelet

Use an Apple silicon Mac with macOS 14 or later and the Xcode Command Line Tools. Run `make` to build and `make test` from a logged-in desktop session. The tests briefly show the sample windows. They do not select a capture source.

## Where to start

- `Sources/Controller.swift` manages the macOS picker, stream and windows.
- `Sources/Canvas.swift` draws the preview and handles input.
- `Sources/Crop.swift` converts AppKit positions to normalized image coordinates.
- `Sources/Artwork.swift` draws the icon and sample tiles.
- `Tests/main.swift` checks selection geometry and renders the floating panel.

For interface changes run `make screenshots` and review the images under `docs/`. Keep real calls and personal information out of screenshots, issues and logs.

## Before a pull request

Run the tests and describe your macOS version and what you tested. For capture changes, try a window with moving content. Cover it with another window, move and resize the panel, adjust the crop and stop sharing. Confirm the preview closes and the capture indicator clears. Include a small regression test for a bug fix where practical.

## Packaging

Update both version fields in `Resources/Info.plist` and the changelog. Run `make release` to create an ad hoc signed build, a DMG, a ZIP and SHA-256 checksums in `build/`. Verify both downloads on another Mac before publishing. The build does not use a Developer ID certificate or Apple's notarization service.
