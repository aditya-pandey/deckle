import AppKit

/// Deckle's own icon: a folder cut down through four sheets of paper.
func drawAppIcon(_ px: Int) -> CGImage {
    let c = Canvas(px)
    let tile = rrect(100, 100, 824, 824, 186)
    c.sheet(tile, Stock.cobalt, lift: 0.9)
    let o = pt(512, 511)
    func cut(_ s: CGFloat) -> CGPath { Folder.back.scaled(s, about: o).moved(0, 4) }
    c.clipped(tile) {
        c.hole(cut(0.66), Stock.berry, depth: 1.3) {
            c.hole(cut(0.52), Stock.tangerine, depth: 1.1) {
                c.hole(cut(0.38), Stock.butter) {
                    c.hole(cut(0.24), Stock.cream, depth: 0.8)
                }
            }
        }
    }
    return c.image
}

func writeAppIcon(to path: String) throws {
    let set = NSTemporaryDirectory() + "deckle-\(UUID().uuidString).iconset"
    try FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(atPath: set) }
    for pt in [16, 32, 128, 256, 512] {
        try writePNG(drawAppIcon(pt), "\(set)/icon_\(pt)x\(pt).png")
        try writePNG(drawAppIcon(pt * 2), "\(set)/icon_\(pt)x\(pt)@2x.png", dpi: 144)
    }
    try iconutil(set, path)
}
