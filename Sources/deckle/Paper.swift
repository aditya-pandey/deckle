import AppKit

// Everything is drawn on a 1024-unit grid, y pointing down.
// The footprint (42...982 x 134...888) matches Apple's own folder so icons line up in Finder.
enum Folder {
    static let left: CGFloat = 42, right: CGFloat = 982
    static let tabTop: CGFloat = 134, backTop: CGFloat = 201, bottom: CGFloat = 888
    static let corner: CGFloat = 66

    static let back: CGPath = {
        let p = CGMutablePath()
        p.move(to: pt(left, 500))
        p.addLine(to: pt(left, tabTop + 62))
        p.addQuadCurve(to: pt(left + 62, tabTop), control: pt(left, tabTop))
        p.addLine(to: pt(330, tabTop))
        p.addCurve(to: pt(436, backTop), control1: pt(384, tabTop), control2: pt(382, backTop))
        p.addLine(to: pt(right - 62, backTop))
        p.addQuadCurve(to: pt(right, backTop + 62), control: pt(right, backTop))
        p.addLine(to: pt(right, bottom - corner))
        p.addQuadCurve(to: pt(right - corner, bottom), control: pt(right, bottom))
        p.addLine(to: pt(left + corner, bottom))
        p.addQuadCurve(to: pt(left, bottom - corner), control: pt(left, bottom))
        p.closeSubpath()
        return p
    }()

    /// The area inside the folder where loose sheets live.
    static let well = rrect(66, 234, 892, 640, 40)
}

// MARK: geometry helpers

func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

func rrect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> CGPath {
    let r = min(r, w / 2, h / 2)
    return CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r, transform: nil)
}

func disc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGPath {
    CGPath(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r), transform: nil)
}

/// Polygon whose corners are softened by `r`.
func poly(_ pts: [(CGFloat, CGFloat)], _ r: CGFloat = 0) -> CGPath {
    poly(pts.map { ($0.0, $0.1, r) })
}

func poly(_ v: [(CGFloat, CGFloat, CGFloat)]) -> CGPath {
    let p = CGMutablePath(), n = v.count
    func mid(_ a: Int, _ b: Int) -> CGPoint { pt((v[a].0 + v[b].0) / 2, (v[a].1 + v[b].1) / 2) }
    p.move(to: mid(n - 1, 0))
    for i in 0..<n {
        let c = pt(v[i].0, v[i].1), next = mid(i, (i + 1) % n)
        if v[i].2 > 0 { p.addArc(tangent1End: c, tangent2End: next, radius: v[i].2) } else { p.addLine(to: c) }
        p.addLine(to: next)
    }
    p.closeSubpath()
    return p
}

extension CGPath {
    func turned(_ degrees: CGFloat, about c: CGPoint) -> CGPath {
        var t = CGAffineTransform(translationX: c.x, y: c.y).rotated(by: degrees * .pi / 180).translatedBy(x: -c.x, y: -c.y)
        return copy(using: &t)!
    }
    func moved(_ dx: CGFloat, _ dy: CGFloat) -> CGPath {
        var t = CGAffineTransform(translationX: dx, y: dy)
        return copy(using: &t)!
    }
    func scaled(_ s: CGFloat, about c: CGPoint) -> CGPath {
        var t = CGAffineTransform(translationX: c.x, y: c.y).scaledBy(x: s, y: s).translatedBy(x: -c.x, y: -c.y)
        return copy(using: &t)!
    }
    func stroked(_ w: CGFloat, cap: CGLineCap = .round, join: CGLineJoin = .round) -> CGPath {
        copy(strokingWithWidth: w, lineCap: cap, lineJoin: join, miterLimit: 10).normalized()
    }
}

func joined(_ parts: [CGPath]) -> CGPath { parts.dropFirst().reduce(parts[0]) { $0.union($1) } }

/// A pocket: full folder width, square to the bottom, with any top edge (left to right points: x, y, corner radius).
func pocket(_ edge: [(CGFloat, CGFloat, CGFloat)]) -> CGPath {
    poly(edge + [(Folder.right, Folder.bottom, 52), (Folder.left, Folder.bottom, 52)])
}

func pocket(flat y: CGFloat, _ r: CGFloat = 52) -> CGPath { pocket([(Folder.left, y, r), (Folder.right, y, r)]) }

/// A pocket whose top edge follows a function of x.
func pocket(curve f: (CGFloat) -> CGFloat, from l: CGFloat = Folder.left, to r: CGFloat = Folder.right) -> CGPath {
    let p = CGMutablePath(), b = Folder.bottom, c: CGFloat = 60
    p.move(to: pt(l, f(l)))
    var x = l
    while x < r { x = min(x + 3, r); p.addLine(to: pt(x, f(x))) }
    p.addLine(to: pt(r, b - c)); p.addQuadCurve(to: pt(r - c, b), control: pt(r, b))
    p.addLine(to: pt(l + c, b)); p.addQuadCurve(to: pt(l, b - c), control: pt(l, b))
    p.closeSubpath()
    return p
}

// Repeatable randomness, so every build gives identical icons.
struct Dice: RandomNumberGenerator {
    var s: UInt64
    init(_ seed: UInt64) { s = seed &* 0x9E3779B97F4A7C15 | 1 }
    mutating func next() -> UInt64 { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s }
    mutating func roll(_ r: ClosedRange<CGFloat>) -> CGFloat { CGFloat.random(in: r, using: &self) }
}

// MARK: colour

struct Ink: Equatable {
    var r, g, b: CGFloat
    init(_ hex: Int) {
        r = CGFloat(hex >> 16 & 255) / 255; g = CGFloat(hex >> 8 & 255) / 255; b = CGFloat(hex & 255) / 255
    }
    var hex: Int { Int((r * 255).rounded()) << 16 | Int((g * 255).rounded()) << 8 | Int((b * 255).rounded()) }
    func mix(_ o: Ink, _ t: CGFloat) -> Ink {
        var c = self
        c.r += (o.r - r) * t; c.g += (o.g - g) * t; c.b += (o.b - b) * t
        return c
    }
    func lighter(_ t: CGFloat) -> Ink { mix(Ink(0xFFFBF2), t) }
    func darker(_ t: CGFloat) -> Ink { mix(Ink(0x120B1C), t) }
    func cg(_ a: CGFloat = 1) -> CGColor { CGColor(srgbRed: r, green: g, blue: b, alpha: a) }
}

// MARK: the paper renderer

final class Canvas {
    let px: Int
    let ctx: CGContext
    let k: CGFloat
    /// True when there are enough pixels for fine marks such as ruled lines and windows.
    var fine: Bool { px >= 64 }
    /// The pocket's colour, for details that should follow it when recoloured.
    var pocketInk = Ink(0)
    var tiny: Bool { px <= 32 }

    static let space = CGColorSpace(name: CGColorSpace.sRGB)!

    init(_ px: Int) {
        self.px = px
        k = CGFloat(px) / 1024
        ctx = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0, space: Canvas.space,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.translateBy(x: 0, y: CGFloat(px))
        ctx.scaleBy(x: k, y: -k)
        ctx.interpolationQuality = .high
    }

    var image: CGImage { ctx.makeImage()! }

    func clipped(_ p: CGPath, _ body: () -> Void) {
        ctx.saveGState(); ctx.addPath(p); ctx.clip(); body(); ctx.restoreGState()
    }

    private func shadow(_ dy: CGFloat, _ blur: CGFloat, _ a: CGFloat) {
        // Core Graphics shadows ignore the transform, so scale them by hand.
        ctx.setShadow(offset: CGSize(width: 0, height: -dy * k), blur: blur * k, color: Ink(0x1A0F24).cg(a))
    }

    /// One sheet of paper: cast shadow, gently lit face, grain, and a visible cut edge.
    func sheet(_ p: CGPath, _ ink: Ink, lift: CGFloat = 1, grain: Bool = true) {
        ctx.saveGState()
        for (dy, blur, a) in [(6 * lift, 46 * lift, 0.34), (3 * lift, 12 * lift, 0.26)] as [(CGFloat, CGFloat, CGFloat)] {
            shadow(dy, blur, a)
            ctx.addPath(p); ctx.setFillColor(ink.cg()); ctx.fillPath()
        }
        ctx.restoreGState()
        face(p, ink, grain: grain)
    }

    /// A printed or inlaid area: no shadow.
    func print(_ p: CGPath, _ ink: Ink, _ a: CGFloat = 1) {
        ctx.addPath(p); ctx.setFillColor(ink.cg(a)); ctx.fillPath()
    }

    func line(_ p: CGPath, _ ink: Ink, _ w: CGFloat, _ a: CGFloat = 1) {
        ctx.saveGState()
        ctx.addPath(p); ctx.setStrokeColor(ink.cg(a)); ctx.setLineWidth(w); ctx.setLineCap(.round); ctx.setLineJoin(.round)
        ctx.strokePath(); ctx.restoreGState()
    }

    /// A hole punched through the sheet above, showing `ink` underneath.
    func hole(_ p: CGPath, _ ink: Ink, depth: CGFloat = 1, _ inside: () -> Void = {}) {
        clipped(p) {
            let box = p.boundingBoxOfPath
            gradient(ink.darker(0.06), ink.lighter(0.06), box)
            inside()
            let around = CGMutablePath()
            around.addRect(CGRect(x: -400, y: -400, width: 1824, height: 1824)); around.addPath(p)
            for (dy, blur, a) in [(14 * depth, 34 * depth, 0.55), (5 * depth, 8 * depth, 0.35)] as [(CGFloat, CGFloat, CGFloat)] {
                ctx.saveGState(); shadow(dy, blur, a)
                ctx.addPath(around); ctx.setFillColor(Ink(0).cg()); ctx.fillPath(using: .evenOdd)
                ctx.restoreGState()
            }
        }
        // Light catches the lower lip of the cut.
        ctx.saveGState()
        ctx.addPath(p.moved(0, 3)); ctx.addPath(p); ctx.clip(using: .evenOdd)
        ctx.addPath(p); ctx.addPath(p.moved(0, 3)); ctx.setFillColor(Ink(0xFFFFFF).cg(0.28)); ctx.fillPath(using: .evenOdd)
        ctx.restoreGState()
    }

    func glow(_ c: CGPoint, _ r: CGFloat, _ ink: Ink, _ a: CGFloat) {
        let g = CGGradient(colorsSpace: Canvas.space, colors: [ink.cg(a), ink.cg(a * 0.35), ink.cg(0)] as CFArray, locations: [0, 0.45, 1])!
        ctx.drawRadialGradient(g, startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [])
    }

    private func gradient(_ a: Ink, _ b: Ink, _ box: CGRect) {
        let g = CGGradient(colorsSpace: Canvas.space, colors: [a.cg(), b.cg()] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(g, start: pt(0, box.minY), end: pt(0, box.maxY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    private func face(_ p: CGPath, _ ink: Ink, grain: Bool) {
        let box = p.boundingBoxOfPath
        clipped(p) {
            gradient(ink.lighter(0.07), ink.darker(0.07), box)
            if grain && px >= 128 {
                ctx.saveGState(); ctx.setBlendMode(.softLight); ctx.setAlpha(0.5)
                ctx.draw(Canvas.fibre, in: CGRect(x: 0, y: 0, width: 1024, height: 1024)); ctx.restoreGState()
            }
            // Cut edge: lit along the top, shaded along the bottom.
            rim(p, 5, ink.lighter(0.55).cg(0.85))
            rim(p, -4, ink.darker(0.4).cg(0.45))
        }
    }

    private func rim(_ p: CGPath, _ dy: CGFloat, _ c: CGColor) {
        let m = CGMutablePath()
        m.addRect(CGRect(x: -400, y: -400, width: 1824, height: 1824)); m.addPath(p.moved(0, dy))
        ctx.addPath(m); ctx.setFillColor(c); ctx.fillPath(using: .evenOdd)
    }

    /// Soft cold-press paper texture, built once.
    static let fibre: CGImage = {
        let n = 1024
        var d = Dice(77)
        func layer(_ cells: Int) -> CGImage {
            var b = [UInt8](repeating: 0, count: cells * cells)
            for i in b.indices { b[i] = UInt8(d.roll(96...160)) }
            let c = CGContext(data: &b, width: cells, height: cells, bitsPerComponent: 8, bytesPerRow: cells,
                              space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
            return c.makeImage()!
        }
        let c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
        c.interpolationQuality = .high
        let full = CGRect(x: 0, y: 0, width: n, height: n)
        c.draw(layer(340), in: full)
        c.setAlpha(0.45); c.draw(layer(90), in: full)
        c.setLineWidth(1.6); c.setLineCap(.round)
        for _ in 0..<900 {
            let x = d.roll(0...1024), y = d.roll(0...1024), a = d.roll(0...6.28), l = d.roll(8...30)
            c.setStrokeColor(gray: d.roll(0...1) > 0.5 ? 0.85 : 0.2, alpha: 0.22)
            c.move(to: pt(x, y))
            c.addQuadCurve(to: pt(x + cos(a) * l, y + sin(a) * l), control: pt(x + cos(a + 0.6) * l / 2, y + sin(a + 0.6) * l / 2))
            c.strokePath()
        }
        return c.makeImage()!
    }()
}

// MARK: an icon

struct Icon {
    let slug: String, title: String
    var back: Ink, front: Ink
    let pocket: CGPath
    /// Drawn behind the pocket.
    let scene: (Canvas) -> Void
    /// Drawn in front of it.
    let over: (Canvas) -> Void

    init(slug: String, title: String, back: Ink, front: Ink, pocket: CGPath,
         scene: @escaping (Canvas) -> Void, over: @escaping (Canvas) -> Void = { _ in }) {
        (self.slug, self.title, self.back, self.front, self.pocket, self.scene, self.over) = (slug, title, back, front, pocket, scene, over)
    }

    func draw(_ px: Int) -> CGImage {
        let c = Canvas(px)
        c.pocketInk = front
        c.sheet(Folder.back, back, lift: 0.55)
        c.clipped(Folder.back) {
            c.ctx.saveGState()
            c.ctx.addPath(Folder.well); c.ctx.clip()
            scene(c)
            c.ctx.restoreGState()
            c.sheet(pocket, front)
            if px >= 128 { // the scored crease every paper folder has
                for y in [822, 846] as [CGFloat] {
                    c.print(CGPath(rect: CGRect(x: 42, y: y, width: 940, height: 2.5), transform: nil), front.darker(0.5), 0.28)
                    c.print(CGPath(rect: CGRect(x: 42, y: y + 2.5, width: 940, height: 2), transform: nil), front.lighter(0.6), 0.32)
                }
            }
            over(c)
        }
        return c.image
    }
}
