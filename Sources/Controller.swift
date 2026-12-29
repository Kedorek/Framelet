import AVFoundation
import Cocoa
import ScreenCaptureKit

final class Controller: NSObject, NSApplicationDelegate, NSWindowDelegate,
  SCContentSharingPickerObserver, SCStreamDelegate, SCStreamOutput
{
  let main = NSWindow(
    contentRect: NSRect(x: 0, y: 0, width: 470, height: 330),
    styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
  let pip = Floating(
    contentRect: NSRect(x: 0, y: 0, width: 300, height: 180),
    styleMask: [.borderless, .resizable, .nonactivatingPanel], backing: .buffered, defer: false)
  let canvas = Canvas()
  let tile = Canvas()
  let picker = SCContentSharingPicker.shared
  var stream: SCStream?
  // Keep live frames in the video compositor. CGImage is only used by the static sample.
  var video: AVSampleBufferDisplayLayer?
  var liveSize: CGSize?
  var sourceSize: CGSize? {
    liveSize ?? frame.map { CGSize(width: $0.width, height: $0.height) }
  }
  let queue = DispatchQueue(label: "Framelet.capture")
  // Drop frames when the main thread is still presenting the last one.
  let gate = DispatchSemaphore(value: 1)
  var priorPanel: CGRect?
  var frame: CGImage?
  var region = CGRect(x: 0, y: 0, width: 1, height: 1)
  var message = "Start a FaceTime call and leave its window open."
  func applicationDidFinishLaunching(_ notification: Notification) {
    let bar = NSMenu()
    let menu = NSMenu()
    let root = NSMenuItem()
    bar.addItem(root)
    root.submenu = menu
    for (name, action, key) in [
      ("Choose Window…", #selector(pick), "o"), ("Adjust Crop", #selector(edit), "r"),
      ("Stop Viewing", #selector(stop), "w"),
      ("Quit Framelet", #selector(NSApplication.terminate(_:)), "q"),
    ] {
      let item = menu.addItem(withTitle: name, action: action, keyEquivalent: key)
      item.target = key == "q" ? NSApp : self
    }
    NSApp.mainMenu = bar
    canvas.owner = self
    tile.owner = self
    tile.floating = true
    main.title = "Framelet"
    main.isReleasedWhenClosed = false
    main.delegate = self
    main.appearance = NSAppearance(named: .darkAqua)
    install(canvas, in: main)
    install(tile, in: pip)
    pip.hidesOnDeactivate = false
    pip.level = .floating
    pip.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    pip.isOpaque = false
    pip.backgroundColor = .clear
    pip.hasShadow = true
    pip.contentView?.layer?.cornerRadius = 10
    pip.contentView?.layer?.masksToBounds = true
    var config = SCContentSharingPickerConfiguration()
    config.allowedPickerModes = [.singleWindow]
    config.excludedBundleIDs = [Bundle.main.bundleIdentifier ?? "org.frameletapp.Framelet"]
    picker.defaultConfiguration = config
    picker.add(self)
    picker.isActive = true
    main.center()
    front()
  }
  private func install(_ overlay: Canvas, in window: NSWindow) {
    let host = NSView(frame: window.contentView!.bounds)
    host.wantsLayer = true
    host.layer?.backgroundColor = ink.cgColor
    host.layer?.masksToBounds = true
    window.contentView = host
    overlay.frame = host.bounds
    overlay.autoresizingMask = [.width, .height]
    overlay.wantsLayer = true
    host.addSubview(overlay)
  }

  func layoutVideo(in overlay: Canvas) {
    guard let video, let host = overlay.superview?.layer, video.superlayer === host else { return }
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    if overlay.floating {
      video.frame = videoRect(region, in: overlay.bounds, flipped: host.isGeometryFlipped)
    } else {
      video.frame = overlay.area
    }
    CATransaction.commit()
  }

  private func attachVideo(to overlay: Canvas) {
    guard let video, let host = overlay.superview?.layer else { return }
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    host.insertSublayer(video, at: 0)
    layoutVideo(in: overlay)
    CATransaction.commit()
  }

  func front() {
    main.makeFirstResponder(canvas)
    main.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    canvas.needsDisplay = true
    main.invalidateCursorRects(for: canvas)
  }
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    if stream != nil || frame != nil { stop() } else { NSApp.terminate(nil) }
    return false
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    if pip.isVisible { edit() } else { front() }
    return true
  }
  func applicationWillTerminate(_ notification: Notification) {
    picker.remove(self)
    picker.isActive = false
    stream?.stopCapture(completionHandler: nil)
  }
  func clear() {
    let old = stream
    stream = nil
    old?.stopCapture(completionHandler: nil)
    pip.orderOut(nil)
    video?.removeFromSuperlayer()
    video?.sampleBufferRenderer.flush()
    video = nil
    liveSize = nil
    frame = nil
    priorPanel = nil
    tile.hover = false
    tile.buttons.removeAll()
    canvas.buttons.removeAll()
    tile.needsDisplay = true
    canvas.start = nil
    canvas.current = nil
  }
  @objc func stop() {
    clear()
    message = "Start a FaceTime call and leave its window open."
    main.setContentSize(NSSize(width: 470, height: 330))
    main.center()
    front()
  }
  @objc func pick() {
    stop()
    picker.present(using: .window)
  }
  func preview(_ image: CGImage) {
    clear()
    frame = image
    edit()
  }
  @objc func edit() {
    guard let sizeInPixels = sourceSize else { return }
    if pip.isVisible { priorPanel = pip.frame }
    let screen =
      (pip.isVisible ? pip.screen : main.screen)?.visibleFrame ?? NSScreen.main!.visibleFrame
    canvas.start = nil
    canvas.current = nil
    canvas.buttons.removeAll()
    pip.orderOut(nil)
    let size = AVMakeRect(
      aspectRatio: sizeInPixels,
      insideRect: CGRect(x: 0, y: 0, width: screen.width * 0.8, height: screen.height * 0.76)
    ).size
    main.setContentSize(NSSize(width: max(460, size.width + 28), height: size.height + 60))
    attachVideo(to: canvas)
    main.setFrameOrigin(
      CGPoint(x: screen.midX - main.frame.width / 2, y: screen.midY - main.frame.height / 2))
    front()
  }
  func cancelCrop() {
    canvas.start = nil
    canvas.current = nil
    if priorPanel != nil { show(region) } else { stop() }
  }
  func show(_ crop: CGRect) {
    guard let sizeInPixels = sourceSize else { return }
    region = crop
    let screen = (main.screen ?? NSScreen.main!).visibleFrame
    let aspect = pixelRect(crop, sizeInPixels).size
    let target = panelFrame(aspect: aspect, on: screen, previous: priorPanel)
    priorPanel = nil
    tile.buttons.removeAll()
    tile.hover = false
    pip.contentMinSize = CGSize(width: min(54, target.width), height: min(36, target.height))
    pip.contentAspectRatio = aspect
    pip.setFrame(target, display: true)
    attachVideo(to: tile)
    main.orderOut(nil)
    pip.orderFrontRegardless()
    tile.needsDisplay = true
  }
  func fail(_ error: Error) {
    stop()
    let alert = NSAlert(error: error)
    alert.beginSheetModal(for: main)
  }
  func contentSharingPicker(_ picker: SCContentSharingPicker, didCancelFor stream: SCStream?) {
    DispatchQueue.main.async { self.front() }
  }
  func contentSharingPickerStartDidFailWithError(_ error: Error) {
    DispatchQueue.main.async { self.fail(error) }
  }
  func contentSharingPicker(
    _ picker: SCContentSharingPicker, didUpdateWith filter: SCContentFilter, for stream: SCStream?
  ) {
    DispatchQueue.main.async { self.begin(filter) }
  }
  func begin(_ filter: SCContentFilter) {
    clear()
    message = "Waiting for video… Keep the selected window open."
    canvas.needsDisplay = true
    let config = SCStreamConfiguration()
    let rect = filter.contentRect
    guard rect.width > 0, rect.height > 0 else {
      stop()
      message = "No video area found. Choose another window."
      return
    }
    let scale = min(max(1, CGFloat(filter.pointPixelScale)), 1920 / max(1, rect.width, rect.height))
    config.width = max(2, Int(rect.width * scale))
    config.height = max(2, Int(rect.height * scale))
    config.showsCursor = false
    config.capturesAudio = false
    config.ignoreShadowsSingleWindow = true
    config.ignoreGlobalClipSingleWindow = true
    config.minimumFrameInterval = CMTime(value: 1, timescale: 30)
    config.pixelFormat = kCVPixelFormatType_32BGRA
    let s = SCStream(filter: filter, configuration: config, delegate: self)
    stream = s
    do {
      try s.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
      s.startCapture { error in
        if let error { self.stream(s, didStopWithError: error) }
      }
    } catch { fail(error) }
  }
  func stream(_ stream: SCStream, didStopWithError error: Error) {
    DispatchQueue.main.async {
      if self.stream === stream { self.fail(error) }
    }
  }
  func stream(
    _ stream: SCStream, didOutputSampleBuffer buffer: CMSampleBuffer, of type: SCStreamOutputType
  ) {
    guard type == .screen, buffer.isValid,
      let info =
        (CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false)
        as? [[SCStreamFrameInfo: Any]])?.first,
      let value = info[.status] as? Int, let status = SCFrameStatus(rawValue: value)
    else { return }
    // Do not leave the last private frame on screen when the source goes away.
    if status == .blank || status == .suspended || status == .stopped {
      DispatchQueue.main.async {
        guard self.stream === stream else { return }
        self.stop()
        self.message = "Capture stopped. Reopen the window and try again."
        self.canvas.needsDisplay = true
      }
      return
    }
    guard status == .complete, let pb = buffer.imageBuffer,
      gate.wait(timeout: .now()) == .success
    else { return }
    let size = CGSize(width: CVPixelBufferGetWidth(pb), height: CVPixelBufferGetHeight(pb))
    DispatchQueue.main.async {
      defer { self.gate.signal() }
      guard self.stream === stream else { return }
      if self.video == nil {
        self.liveSize = size
        let layer = AVSampleBufferDisplayLayer()
        layer.videoGravity = .resize
        self.video = layer
        self.edit()
      }
      guard let renderer = self.video?.sampleBufferRenderer else { return }
      if renderer.status == .failed || renderer.requiresFlushToResumeDecoding { renderer.flush() }
      guard renderer.isReadyForMoreMediaData else { return }
      // A live preview should never queue frames against the source clock.
      buffer.sampleAttachments[0][.displayImmediately] = true
      renderer.enqueue(buffer)
    }
  }
}
