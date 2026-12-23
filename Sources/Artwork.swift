import Cocoa

let mint = NSColor(srgbRed: 0.37, green: 0.93, blue: 0.79, alpha: 1)
let ink = NSColor(srgbRed: 0.055, green: 0.078, blue: 0.12, alpha: 1)
let secondary = NSColor(white: 0.77, alpha: 1)
func rounded(_ rect: CGRect, _ radius: CGFloat, _ color: NSColor) {
  color.setFill()
  NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}
func mark(_ box: CGRect) {
  let t = NSAffineTransform()
  t.translateX(by: box.minX, yBy: box.minY)
  t.scale(by: box.width / 100)
  NSGraphicsContext.saveGraphicsState()
  t.concat()
  rounded(CGRect(x: 8, y: 8, width: 84, height: 84), 19, ink)
  rounded(CGRect(x: 21, y: 31, width: 58, height: 42), 8, mint)
  rounded(CGRect(x: 26, y: 36, width: 48, height: 32), 4, ink)
  rounded(CGRect(x: 42, y: 20, width: 42, height: 32), 7, ink)
  rounded(CGRect(x: 46, y: 24, width: 34, height: 24), 5, mint)
  NSGraphicsContext.restoreGraphicsState()
}
func label(
  _ text: String, _ r: CGRect, _ size: CGFloat, _ weight: NSFont.Weight = .medium,
  _ color: NSColor = .white
) {
  let p = NSMutableParagraphStyle()
  p.alignment = .center
  p.lineBreakMode = .byTruncatingTail
  (text as NSString).draw(
    in: r,
    withAttributes: [
      .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color,
      .paragraphStyle: p,
    ])
}
func sample() -> CGImage {
  let img = NSImage(size: NSSize(width: 960, height: 540))
  img.lockFocus()
  for (i, color) in [mint, NSColor.systemIndigo, NSColor.systemOrange, NSColor.systemPink]
    .enumerated()
  {
    let r = CGRect(x: i % 2 * 480, y: i < 2 ? 270 : 0, width: 480, height: 270)
    rounded(r, 0, ink)
    rounded(r.insetBy(dx: 6, dy: 6), 18, color.withAlphaComponent(0.24))
    label(
      ["A", "B", "C", "D"][i], CGRect(x: r.minX, y: r.midY - 54, width: 480, height: 108), 88,
      .heavy, color)
  }
  img.unlockFocus()
  return img.cgImage(forProposedRect: nil, context: nil, hints: nil)!
}
