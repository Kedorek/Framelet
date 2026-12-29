import Cocoa

// Selection coordinates are normalized from the top left of the captured image.
func cropRect(_ a: CGPoint, _ b: CGPoint, in area: CGRect) -> CGRect? {
  let r = CGRect(x: min(a.x, b.x), y: min(a.y, b.y), width: abs(a.x - b.x), height: abs(a.y - b.y))
    .intersection(area)
  guard r.width >= 10, r.height >= 10 else { return nil }
  return CGRect(
    x: (r.minX - area.minX) / area.width, y: (area.maxY - r.maxY) / area.height,
    width: r.width / area.width, height: r.height / area.height)
}
func pixels(_ r: CGRect, _ frame: CGImage) -> CGRect {
  pixelRect(r, CGSize(width: frame.width, height: frame.height))
}

func pixelRect(_ r: CGRect, _ size: CGSize) -> CGRect {
  r.applying(CGAffineTransform(scaleX: size.width, y: size.height)).integral.intersection(
    CGRect(origin: .zero, size: size))
}

// Clip the scaled live surface at the panel edges. No bitmap is copied.
func videoRect(_ crop: CGRect, in panel: CGRect, flipped: Bool) -> CGRect {
  let w = panel.width / crop.width
  let h = panel.height / crop.height
  return CGRect(
    x: panel.minX - crop.minX * w, y: panel.minY - (flipped ? crop.minY : 1 - crop.maxY) * h,
    width: w, height: h)
}

// Preserve the nearest screen corner and fit a new crop in the previous footprint.
func panelFrame(aspect: CGSize, on screen: CGRect, previous: CGRect?) -> CGRect {
  let space = screen.insetBy(dx: 10, dy: 10)
  let box = previous ?? CGRect(x: screen.maxX - 342, y: screen.minY + 22, width: 320, height: 300)
  let ratio = aspect.width / aspect.height
  let height = min(
    space.height, space.width / ratio,
    max(min(box.height, box.width / ratio), 36, 54 / ratio))
  let width = height * ratio
  let x = box.midX > screen.midX ? box.maxX - width : box.minX
  let y = box.midY > screen.midY ? box.maxY - height : box.minY
  return CGRect(
    x: min(max(space.minX, x), space.maxX - width),
    y: min(max(space.minY, y), space.maxY - height),
    width: width, height: height)
}
