# Framelet changelog

## Framelet 1.0.1 · Movie night, lighter on the Mac 🍿

Keeping a tiny call in the corner used to mean turning the **entire window** into a new image up to 30 times a second. Framelet now sends live frames straight to the macOS video renderer and clips the view to your selection.

That cut **average CPU use by 87%** in our 1080p test. We kept the same Retina capture resolution and 30 fps limit.

| 1080p picture-in-picture | Before | After |
| --- | ---: | ---: |
| Average CPU | 26.91% | **3.41%** |
| Peak CPU (one second) | 33.69% | **4.83%** |
| Active memory footprint | 115 MB | **48 MB** |
| Frames accepted per second | 29.25 | 29.25 |
| CPU after stopping | 0.07% | 0.06% |

<details>
<summary>How we tested and what we still want to check</summary>

On an M1 MacBook Air, we captured an animated test window at 1920 × 1080 and showed one quarter in a 320 × 180 point panel. We measured two 12-second runs per build after warmup. Frame counts reflect what the renderer accepted. Actual display timing and performance during a FaceTime call may vary.

The app’s energy counter fell, but interrupt wakeups increased from about 12 to 64 per second. We haven’t measured the effect on whole-Mac battery life yet.

We also checked that the crop stays aligned when resizing, switching corners and returning to the editor. Stopping capture releases the video renderer.

</details>

## Framelet 1.0.0

Draw a rectangle inside a window and keep a live crop above your other apps. Move the panel, resize it or change the crop without leaving your call.

- Choose a single window with the macOS sharing picker.
- Practice with the built-in sample without sharing a window.
- Resize down to a tiny panel and right-click for controls.
- Adjust the crop without losing your spot. Press Escape to undo a crop in progress.
- Clear the picture if macOS reports that capture went blank or was suspended.

### Downloads

For Apple silicon Macs running macOS 14 or later, open the DMG and drag Framelet to Applications, or extract the ZIP. Both contain the same locally signed app. Apple has not notarized this release, so macOS may block it. SHA-256 checksums are included for both files.

### Known limitations

The selection does not track faces. Changing the call layout may require a new crop. Minimized windows can freeze and protected content may appear blank. The sample tests cover cropping, resizing and stopping. A live FaceTime call has not yet been verified.
