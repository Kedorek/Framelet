import Cocoa

do {
  _ = NSApplication.shared
  let f = sample()
  let box = CGRect(x: 10, y: 20, width: 600, height: 400)
  let r = cropRect(CGPoint(x: 310, y: 220), CGPoint(x: 0, y: 440), in: box)!
  precondition(cropRect(CGPoint(x: 0, y: 440), CGPoint(x: 310, y: 220), in: box) == r)
  precondition(r == CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
  precondition(cropRect(.zero, .zero, in: box) == nil)
  let part = f.cropping(to: pixels(r, f))!
  precondition(part.width * 2 == f.width && part.height * 2 == f.height)
  let c = NSBitmapImageRep(cgImage: part).colorAt(x: part.width / 4, y: part.height / 4)!
    .usingColorSpace(.deviceRGB)!
  precondition(c.greenComponent > c.redComponent)
  print("Crop geometry, clipping, zero size and top-left sample passed")

}
func snapshot(_ view: NSView, _ name: String) throws -> NSBitmapImageRep {
  view.displayIfNeeded()
  let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
  view.cacheDisplay(in: view.bounds, to: bitmap)
  if CommandLine.arguments.contains("--screenshots") {
    let url = URL(fileURLWithPath: "docs/\(name).png")
    try bitmap.representation(using: .png, properties: [:])!.write(to: url)
  }
  return bitmap
}

let controller = Controller()
controller.applicationDidFinishLaunching(
  Notification(name: NSApplication.didFinishLaunchingNotification))
_ = try snapshot(controller.canvas, "welcome")
controller.preview(sample())
let view = controller.canvas
controller.main.setContentSize(CGSize(width: 668, height: 420))
controller.main.layoutIfNeeded()
let area = view.area
let a = CGPoint(x: area.midX, y: area.midY)
let b = CGPoint(x: area.maxX, y: area.minY)
view.start = a
view.current = b
view.needsDisplay = true
_ = try snapshot(view, "selection")
controller.show(cropRect(a, b, in: area)!)
let panel = controller.pip
precondition(panel.isVisible && !controller.main.isVisible)
panel.setContentSize(NSSize(width: 192, height: 108))
panel.display()
precondition(panel.frame.width == 192)
controller.tile.hover = true
controller.tile.needsDisplay = true
let picture = try snapshot(controller.tile, "floating")
let pixel = picture.colorAt(x: picture.pixelsWide / 4, y: picture.pixelsHigh / 2)!.usingColorSpace(
  .deviceRGB)!
precondition(pixel.redComponent > pixel.greenComponent)
controller.stop()
precondition(controller.frame == nil && !panel.isVisible && controller.main.isVisible)
print("Floating crop, resizing and stop passed")

let screen = CGRect(x: -1920, y: 0, width: 1920, height: 1080)
for aspect in [
  CGSize(width: 1, height: 100), CGSize(width: 90, height: 1), CGSize(width: 16, height: 9),
] {
  let projected = panelFrame(
    aspect: aspect, on: screen, previous: CGRect(x: 1300, y: 200, width: 110, height: 110))
  precondition(screen.contains(projected))
  precondition(abs(projected.width / projected.height - aspect.width / aspect.height) < 0.001)
}
controller.preview(sample())
controller.show(CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
panel.setContentSize(CGSize(width: 80, height: 45))
let original = panel.frame
precondition(original.width == 80 && original.height == 45)
controller.edit()
precondition(!panel.isVisible && controller.main.isVisible)
view.cancelOperation(nil)
precondition(panel.isVisible && abs(panel.frame.minX - original.minX) < 1)
precondition(abs(panel.frame.width - original.width) < 1)
controller.edit()
controller.show(CGRect(x: 0.5, y: 0.5, width: 0.5, height: 0.5))
precondition(abs(panel.frame.minY - original.minY) < 1)
controller.stop()
precondition(controller.priorPanel == nil)
controller.preview(sample())
view.cancelOperation(nil)
precondition(controller.frame == nil && !panel.isVisible)
print("Small panel, multi-display geometry, crop cancellation and placement passed")

// The live video layer must align the same top-left crop as the bitmap sample.
let panelBounds = CGRect(x: 0, y: 0, width: 320, height: 180)
for flipped in [true, false] {
  for x: CGFloat in [0, 0.25, 0.5] {
    for y: CGFloat in [0, 0.25, 0.5] {
      let region = CGRect(x: x, y: y, width: 0.5, height: 0.5)
      let surface = videoRect(region, in: panelBounds, flipped: flipped)
      precondition(surface.size == CGSize(width: 640, height: 360))
      precondition(surface.contains(panelBounds))
      precondition(surface.minX == -640 * x)
      precondition(surface.minY == -360 * (flipped ? y : 0.5 - y))
    }
  }
}
let full = CGRect(x: 0, y: 0, width: 1, height: 1)
precondition(videoRect(full, in: panelBounds, flipped: false) == panelBounds)
precondition(controller.video == nil && controller.liveSize == nil)
print("Live crop geometry, coordinate systems and inactive renderer passed")
