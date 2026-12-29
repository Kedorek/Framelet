<p align="center"><img src="docs/icon.png" width="96" alt=""></p>
<h1 align="center">Framelet</h1>
<p align="center"><strong>Keep part of a Mac window in picture-in-picture.</strong></p>
<p align="center">Apple silicon · macOS 14+ · Swift · MIT</p>

Watch a movie full screen and keep a small view of your call in the corner. Choose a window, drag around the part you care about, and move the floating picture wherever it fits. Only your view changes.

https://github.com/user-attachments/assets/bde610d7-15fa-47d6-854d-7a654a1522f6

<details>
<summary>View screenshots of the crop tool and floating window</summary>

<p align="center">
  <img src="docs/selection.png" width="62%" alt="Drawing a crop around tile D in the sample window">
  &nbsp;&nbsp;
  <img src="docs/floating.png" width="30%" alt="Tile D in a small floating window with Crop and Close controls">
</p>

</details>

<p align="center"><a href="https://buymeacoffee.com/kedorek"><img src="https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=000000" alt="Buy me a coffee" height="30"></a></p>

[🍿 What's new on main](CHANGELOG.md) · The latest performance improvements are available from source. The 1.0.0 downloads still use the original renderer.

## Install

Choose a download from [GitHub Releases](https://github.com/Kedorek/Framelet/releases).

- **DMG** — Open the disk image, drag Framelet to Applications, then eject the disk.
- **ZIP** — Extract the archive and move Framelet.app to Applications.

Open Framelet from Applications. This early release is signed locally and has no Apple notarization. macOS may block a downloaded copy. You can review the source and build locally using the instructions below.

If the warning only says Apple cannot verify the developer or check for malware, first check that you trust the release and its source. After trying to open Framelet, go to **System Settings → Privacy & Security → Open Anyway** and confirm for Framelet. Do not override a warning about damage or detected malware. See [Apple’s guide to opening Mac apps](https://support.apple.com/en-us/102445).

## Try it

1. Click **Try a sample** to practice with four tiles. For live video, open your call and click **Choose Window…** in Framelet.
2. Select the source window in the macOS picker. Drag around the area you want to keep and release.
3. Drag the floating picture to move it. Drag an edge or corner to resize.
4. Hover and click **Crop** to adjust the selection or **×** to stop. For a tiny panel, right-click to get the same controls.
5. While adjusting the crop, press **Esc** to return to the previous view. On the first selection, **Esc** stops the preview.

Framelet keeps the panel near the same corner when you crop again. It only remembers your placement during that session.

Leave the source window open behind your other apps. Minimizing it may freeze the picture or stop capture. The crop stays in the same relative position, so select it again if the call layout changes. Some apps may hide video from window capture. Live FaceTime compatibility still needs confirmation.

## Privacy

Framelet receives frames from the selected window, including areas outside the crop, and crops them in memory. It requests no audio, writes no call recordings and sends no frames over the network. The macOS sharing indicator may appear during capture. Stopping the preview leaves your call running.

## Build from source

On an Apple silicon Mac with the Xcode Command Line Tools installed, run these commands from the repository directory.

```sh
make
make test
open build/Framelet.app
```

The app uses AppKit, ScreenCaptureKit and Core Image. No third-party dependencies are required. Tests use sample content in a logged-in Mac desktop session.

[Contributing](CONTRIBUTING.md) · [Release notes](CHANGELOG.md) · [MIT license](LICENSE)
