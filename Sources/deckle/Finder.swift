import AppKit

/// Reading and changing the icons of real folders.
enum FolderIcon {
    struct Refused: Error { let url: URL }

    /// What a folder looked like before a change. `image` is nil when it had the standard macOS icon.
    struct Before { let url: URL, image: NSImage? }

    static func image(_ icon: Icon) -> NSImage {
        let image = NSImage(size: NSSize(width: 512, height: 512))
        for px in [16, 32, 64, 128, 256, 512, 1024] {
            let r = NSBitmapImageRep(cgImage: icon.draw(px))
            if px == 1024 { r.size = NSSize(width: 512, height: 512) }
            image.addRepresentation(r)
        }
        return image
    }

    static func isFolder(_ url: URL) -> Bool {
        let v = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
        return v?.isDirectory == true && v?.isPackage != true
    }

    static func hasCustomIcon(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.appendingPathComponent("Icon\r").path)
    }

    /// Copies the pixels now: the image macOS hands out would otherwise change along with the folder.
    static func remember(_ url: URL) -> Before {
        guard hasCustomIcon(url) else { return Before(url: url, image: nil) }
        let live = NSWorkspace.shared.icon(forFile: url.path), copy = NSImage(size: NSSize(width: 512, height: 512))
        for px in [16, 32, 64, 128, 256, 512, 1024] {
            let c = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0, space: Canvas.space,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let box = NSRect(x: 0, y: 0, width: px, height: px)
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
            live.draw(in: box)
            NSGraphicsContext.restoreGraphicsState()
            let r = NSBitmapImageRep(cgImage: c.makeImage()!)
            if px == 1024 { r.size = NSSize(width: 512, height: 512) }
            copy.addRepresentation(r)
        }
        return Before(url: url, image: copy)
    }

    /// Pass nil to go back to the standard macOS folder.
    static func set(_ image: NSImage?, on url: URL) throws {
        guard isFolder(url), NSWorkspace.shared.setIcon(image, forFile: url.path) else { throw Refused(url: url) }
    }
}

/// Writes a complete .icns, every size drawn separately.
func writeICNS(_ icon: Icon, to path: String) throws {
    let fm = FileManager.default, set = NSTemporaryDirectory() + "deckle-\(UUID().uuidString).iconset"
    try fm.createDirectory(atPath: set, withIntermediateDirectories: true)
    defer { try? fm.removeItem(atPath: set) }
    for pt in [16, 32, 128, 256, 512] {
        try writePNG(icon.draw(pt), "\(set)/icon_\(pt)x\(pt).png")
        try writePNG(icon.draw(pt * 2), "\(set)/icon_\(pt)x\(pt)@2x.png", dpi: 144)
    }
    try iconutil(set, path)
}

func iconutil(_ set: String, _ path: String) throws {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    p.arguments = ["-c", "icns", set, "-o", path]
    try p.run(); p.waitUntilExit()
    if p.terminationStatus != 0 { throw CocoaError(.fileWriteUnknown) }
}

func writePNG(_ i: CGImage, _ path: String, dpi: CGFloat = 72) throws {
    let r = NSBitmapImageRep(cgImage: i)
    r.size = NSSize(width: CGFloat(i.width) * 72 / dpi, height: CGFloat(i.height) * 72 / dpi)
    try r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
