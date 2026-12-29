import AVFoundation
import Cocoa

final class Floating: NSPanel {
  override var canBecomeKey: Bool { true }
}
final class Canvas: NSView {
  weak var owner: Controller!
  var floating = false
  var hover = false
  var start: CGPoint?
  var current: CGPoint?
  var buttons: [(CGRect, () -> Void)] = []
  override var acceptsFirstResponder: Bool { true }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  override func updateTrackingAreas() {
    super.updateTrackingAreas()
    trackingAreas.forEach(removeTrackingArea)
    addTrackingArea(
      NSTrackingArea(
        rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self,
        userInfo: nil))
  }
  override func mouseEntered(with event: NSEvent) {
    hover = true
    needsDisplay = true
  }
  override func mouseExited(with event: NSEvent) {
    hover = false
    needsDisplay = true
  }
  override func layout() {
    super.layout()
    owner?.layoutVideo(in: self)
  }

  var area: CGRect {
    guard let source = owner.sourceSize else { return .zero }
    return AVMakeRect(
      aspectRatio: source,
      insideRect: bounds.insetBy(dx: 14, dy: 10).offsetBy(dx: 0, dy: -20).insetBy(dx: 0, dy: 20))
  }
  override func resetCursorRects() {
    if !floating && owner?.sourceSize != nil { addCursorRect(area, cursor: .crosshair) }
    for (r, _) in buttons { addCursorRect(r, cursor: .pointingHand) }
  }
  func button(_ title: String, _ r: CGRect, _ primary: Bool = false, _ action: @escaping () -> Void)
  {
    rounded(r, min(10, r.height / 2), primary ? mint : ink.withAlphaComponent(0.92))
    label(
      title, CGRect(x: r.minX, y: r.midY - 10, width: r.width, height: 18), 13, .semibold,
      primary ? ink : .white)
    buttons.append((r, action))
  }
  override func draw(_ dirtyRect: NSRect) {
    buttons.removeAll()
    let w = bounds.width
    let h = bounds.height
    let ctx = NSGraphicsContext.current!.cgContext
    if owner.liveSize != nil {
      ctx.clear(bounds)
    } else {
      ink.setFill()
      bounds.fill()
    }
    if owner.sourceSize != nil {
      if floating {
        if let f = owner.frame, let part = f.cropping(to: pixels(owner.region, f)) {
          ctx.draw(part, in: bounds)
        }
        if hover && w >= 90 && h >= 40 {
          button("Crop", CGRect(x: 6, y: h - 32, width: 48, height: 26)) { [weak owner] in
            owner?.edit()
          }
          button("×", CGRect(x: w - 32, y: h - 32, width: 26, height: 26)) { [weak owner] in
            owner?.stop()
          }
        }
      } else {
        if let f = owner.frame { ctx.draw(f, in: area) }
        label(
          owner.priorPanel == nil
            ? "Drag around the part you want to keep"
            : "Drag to crop again or press Esc to go back",
          CGRect(x: 10, y: h - 36, width: w - 140, height: 22), 15, .semibold)
        button("Stop", CGRect(x: w - 82, y: h - 40, width: 68, height: 30), true) { [weak owner] in
          owner?.stop()
        }
        if let a = start, let b = current {
          let r = NSRect(
            x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y)
          ).intersection(area)
          let shade = NSBezierPath(rect: area)
          shade.appendRect(r)
          shade.windingRule = .evenOdd
          NSColor.black.withAlphaComponent(0.6).setFill()
          shade.fill()
          mint.setStroke()
          let edge = NSBezierPath(rect: r)
          edge.lineWidth = 2
          edge.stroke()
        }
      }
    } else {
      mark(CGRect(x: w / 2 - 39, y: h - 108, width: 78, height: 78))
      label("Framelet", CGRect(x: 0, y: h - 151, width: w, height: 40), 29, .bold)
      label(
        owner.message, CGRect(x: 8, y: h - 181, width: w - 16, height: 24), 14, .regular, secondary)
      label(
        "Choose a window, then drag to crop the video.",
        CGRect(x: 0, y: h - 204, width: w, height: 24), 14, .regular, secondary)
      button("Choose Window…", CGRect(x: w / 2 - 104, y: h - 256, width: 208, height: 40), true) {
        [weak owner] in owner?.pick()
      }
      button("Try a sample", CGRect(x: w / 2 - 80, y: h - 299, width: 160, height: 32)) {
        [weak owner] in owner?.preview(sample())
      }
    }
  }
  override func cancelOperation(_ sender: Any?) {
    if !floating && owner.sourceSize != nil { owner.cancelCrop() }
  }
  // Small pictures keep all controls accessible without covering the video.
  override func menu(for event: NSEvent) -> NSMenu? {
    guard floating else { return nil }
    let menu = NSMenu()
    for (title, action) in [
      ("Adjust Crop…", #selector(Controller.edit)), ("Stop Viewing", #selector(Controller.stop)),
    ] {
      menu.addItem(withTitle: title, action: action, keyEquivalent: "").target = owner
    }
    return menu
  }
  override func mouseDown(with event: NSEvent) {
    let p = convert(event.locationInWindow, from: nil)
    if !floating || hover, let hit = buttons.first(where: { $0.0.contains(p) }) {
      hit.1()
      return
    }
    if floating {
      window?.performDrag(with: event)
    } else if owner.sourceSize != nil && area.contains(p) {
      start = p
      current = p
    }
  }
  override func mouseDragged(with event: NSEvent) {
    if start != nil {
      current = convert(event.locationInWindow, from: nil)
      needsDisplay = true
    }
  }
  override func mouseUp(with event: NSEvent) {
    defer {
      start = nil
      current = nil
      needsDisplay = true
    }
    if let a = start, let r = cropRect(a, convert(event.locationInWindow, from: nil), in: area) {
      owner.show(r)
    }
  }
}
