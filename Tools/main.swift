import Cocoa

do {
  let dest = URL(fileURLWithPath: CommandLine.arguments.last!)
  let out = CGImageDestinationCreateWithURL(dest as CFURL, "com.apple.icns" as CFString, 6, nil)!
  for n in [16, 32, 128, 256, 512, 1024] {
    let rep = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n, bitsPerSample: 8, samplesPerPixel: 4,
      hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    mark(CGRect(x: 0, y: 0, width: n, height: n))
    NSGraphicsContext.current = nil
    CGImageDestinationAddImage(out, rep.cgImage!, nil)
  }
  exit(CGImageDestinationFinalize(out) ? 0 : 1)
}
