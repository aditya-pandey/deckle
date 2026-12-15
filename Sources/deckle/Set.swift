import AppKit

// The paper drawer. Every icon is cut from these stocks and nothing else.
enum Stock {
    static let ink = Ink(0x1E2A47), night = Ink(0x141C36), cobalt = Ink(0x2E5BD0), sky = Ink(0x8CC4EC), mist = Ink(0xDCEAF1)
    static let teal = Ink(0x0E6F73), lagoon = Ink(0x2FA7A5), mint = Ink(0xA8DCC5), forest = Ink(0x1C5443), leaf = Ink(0x58A05A)
    static let butter = Ink(0xFADB7C), marigold = Ink(0xF5A62E), tangerine = Ink(0xF07A34), vermilion = Ink(0xDF4632)
    static let rose = Ink(0xF2A0A6), blush = Ink(0xFBDACD), berry = Ink(0xB72C55), plum = Ink(0x5A2A55), lilac = Ink(0xBBA5E0)
    static let cream = Ink(0xFAF1E0), kraft = Ink(0xCF9F6B), cocoa = Ink(0x5E3B2D), stone = Ink(0xC4BCAE), graphite = Ink(0x383B43)
}

private typealias S = Stock
private let L = Folder.left, R = Folder.right

let deckle: [Icon] = [

    // MARK: everyday

    Icon(slug: "documents", title: "Documents", back: S.cobalt.darker(0.25), front: S.cobalt,
         pocket: pocket([(L, 520, 52), (350, 520, 30), (410, 600, 40), (R, 600, 52)])) { c in
        let a = rrect(230, 300, 520, 620, 22).turned(-9, about: pt(490, 800)), b = rrect(330, 286, 520, 620, 22).turned(7, about: pt(560, 800))
        c.sheet(a, S.sky); c.sheet(b, S.butter)
        c.sheet(rrect(262, 268, 520, 640, 22), S.cream)
        c.print(rrect(316, 322, 250, 38, 19), S.cobalt)
        if c.fine { for (i, w) in [412, 412, 412, 320].enumerated() { c.print(rrect(316, 396 + CGFloat(i) * 48, CGFloat(w), 16, 8), S.stone) } }
        else { c.print(rrect(316, 410, 412, 34, 17), S.stone) }
    },

    Icon(slug: "downloads", title: "Downloads", back: S.forest, front: S.teal, pocket: pocket(chute(580, 220))) { c in
        c.sheet(Folder.well, S.cream)
        c.sheet(pocket(chute(290, 200)), S.mint); c.sheet(pocket(chute(435, 210)), S.lagoon)
    } over: { c in
        c.sheet(poly([(452, 262, 22), (572, 262, 22), (572, 440, 14), (690, 440, 26), (512, 636, 26), (334, 440, 26), (452, 440, 14)]), S.vermilion, lift: 1.2)
    },

    Icon(slug: "desktop", title: "Desktop", back: S.plum, front: S.lilac,
         pocket: pocket([(L, 690, 52), (222, 690, 30), (222, 576, 56), (802, 576, 56), (802, 690, 30), (R, 690, 52)])) { c in
        window(c, 120, 268, 470, 420, S.butter); window(c, 420, 330, 500, 420, S.cream)
    } over: { c in
        for (i, k) in [S.vermilion, S.marigold, S.teal, S.cobalt].enumerated() {
            c.sheet(rrect(268 + CGFloat(i) * 128, 618, 104, 104, 30), k, lift: 0.5)
        }
    },

    Icon(slug: "applications", title: "Applications", back: S.graphite, front: S.cream, pocket: pocket(flat: 606)) { c in
        let k = [S.tangerine, S.sky, S.leaf, S.berry, S.cobalt, S.butter, S.vermilion, S.lilac]
        for i in 0..<8 {
            let x = 112 + CGFloat(i % 4) * 208, y = 278 + CGFloat(i / 4) * 204
            var t = rrect(x, y, 176, 176, 48)
            if i == 2 { t = t.turned(13, about: pt(x + 88, y + 88)).moved(6, -8) }
            c.sheet(t, k[i])
        }
    },

    Icon(slug: "screenshots", title: "Screenshots", back: S.teal, front: S.mint, pocket: pocket(flat: 268), scene: { _ in }) { c in
        c.hole(rrect(286, 392, 452, 336, 28), S.blush) {
            c.sheet(disc(590, 520, 62), S.vermilion)
            c.sheet(poly([(200, 700, 0), (420, 530, 24), (600, 690, 20), (700, 620, 20), (900, 800, 0), (200, 800, 0)]), S.teal)
        }
        let w: CGFloat = 40
        for (x, y, sx, sy) in [(212, 322, 1, 1), (812, 322, -1, 1), (212, 798, 1, -1), (812, 798, -1, -1)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            let m = CGMutablePath(); m.move(to: pt(x + 120 * sx, y)); m.addLine(to: pt(x, y)); m.addLine(to: pt(x, y + 110 * sy))
            c.sheet(m.stroked(w), S.forest, lift: 0.6)
        }
    },

    Icon(slug: "archive", title: "Archive", back: S.cocoa.darker(0.2), front: S.cocoa,
         pocket: pocket(curve: { 700 + 26 * sin($0 / 150) + 10 * sin($0 / 61) })) { c in
        let beds: [(CGFloat, Ink)] = [(246, S.cream), (330, S.kraft), (430, S.butter), (520, S.tangerine), (610, S.kraft.darker(0.3))]
        for (i, b) in beds.enumerated() {
            let p = CGFloat(i) * 1.3
            c.sheet(pocket(curve: { b.0 + 24 * sin($0 / 170 + p) + 9 * sin($0 / 70 + p * 2) }), b.1)
        }
        // An ammonite, built from overlapping ribs that grow along a spiral.
        let o = pt(618, 462), n = c.tiny ? 50 : 96
        c.print(disc(o.x, o.y, 18), S.kraft)
        for i in 0..<n {
            let t = CGFloat(i) / CGFloat(n - 1), a = 2.6 + t * .pi * 6.4, q = 126 * pow(2.718, (t - 1) * 2.05)
            c.sheet(disc(o.x + cos(a) * q, o.y + sin(a) * q, max(6, q * 0.36)), i % 2 == 0 ? S.cream : S.kraft.lighter(0.55), lift: 0.26)
        }
    },

    Icon(slug: "private", title: "Private", back: S.night, front: S.graphite, pocket: pocket(flat: 268)) { _ in } over: { c in
        let o = pt(512, 560)
        c.hole(keyhole(o, 1), S.berry, depth: 1.1) {
            c.hole(keyhole(o, 0.74), S.tangerine) { c.hole(keyhole(o, 0.48), S.butter, depth: 0.8) }
        }
    },

    Icon(slug: "cloud", title: "Cloud", back: S.cobalt, front: S.sky,
         pocket: puffs([(150, 690, 120), (330, 640, 130), (530, 690, 120), (710, 650, 120), (880, 690, 130)], 700)) { c in
        c.sheet(disc(700, 400, 128), S.butter)
        c.sheet(puffs([(120, 560, 120), (280, 450, 130), (440, 500, 120), (600, 580, 110), (780, 560, 110), (920, 600, 110)], 580), S.mist)
        c.sheet(puffs([(90, 660, 110), (250, 620, 100), (420, 590, 110), (620, 590, 120), (800, 560, 100), (930, 620, 90)], 660), S.cream)
    },

    // MARK: work

    Icon(slug: "projects", title: "Projects", back: S.tangerine.darker(0.12), front: S.marigold,
         pocket: pocket([(L, 720, 52), (520, 720, 10), (520, 640, 14), (640, 640, 10), (640, 560, 14), (890, 560, 14), (890, 720, 10), (R, 720, 52)])) { c in
        c.sheet(Folder.well, S.cream)
        let k = S.graphite
        let mast = rrect(250, 300, 56, 500, 8), jib = rrect(130, 340, 740, 46, 10)
        let brace = poly([(278, 250), (300, 250), (700, 345), (680, 358), (290, 272), (160, 352), (142, 345)], 2)
        c.sheet(joined([mast, jib, brace, rrect(120, 340, 96, 110, 12)]), k)
        if c.fine { for i in 0..<5 { let y = 420 + CGFloat(i) * 62; let z = CGMutablePath(); z.move(to: pt(262, y)); z.addLine(to: pt(294, y + 31)); z.addLine(to: pt(262, y + 62)); c.line(z, S.cream, 7, 0.8) } }
        c.sheet(rrect(746, 380, 14, 60, 3), k, lift: 0.4)
        c.sheet(rrect(684, 428, 138, 90, 14), S.vermilion)
    },

    Icon(slug: "code", title: "Code", back: S.ink, front: S.lagoon,
         pocket: pocket([(L, 470, 52), (210, 470, 26), (210, 570, 22), (390, 570, 26), (390, 670, 22), (R, 670, 52)])) { c in
        c.sheet(Folder.well, S.night)
        let rows: [(CGFloat, [(CGFloat, Ink)])] = [
            (118, [(190, S.rose), (280, S.mist), (110, S.butter)]), (118, [(120, S.butter), (340, S.sky)]),
            (258, [(230, S.mint), (150, S.rose), (190, S.mist)]), (438, [(130, S.butter), (280, S.sky)]), (438, [(330, S.rose)])]
        for (i, r) in rows.enumerated() {
            var x = r.0
            for (w, k) in r.1 { c.sheet(rrect(x, 288 + CGFloat(i) * 78, w, c.tiny ? 56 : 46, 23), k, lift: 0.5); x += w + 26 }
        }
    },

    Icon(slug: "design", title: "Design", back: S.vermilion.darker(0.15), front: S.cream,
         pocket: pocket(curve: { x in let t = (x - L) / (R - L); return 650 - 110 * sin((t - 0.02) * 2 * .pi) * (1 - 0.15 * t) })) { c in
        c.sheet(poly([(320, 720, 20), (520, 262, 30), (720, 720, 20)]), S.butter)
        c.sheet(disc(258, 430, 148), S.cobalt)
        c.sheet(rrect(650, 330, 250, 250, 16).turned(12, about: pt(775, 455)), S.rose)
    } over: { c in
        guard c.px >= 48 else { return }
        let a = pt(512, 637)
        let h = CGMutablePath(); h.move(to: pt(330, 515)); h.addLine(to: pt(694, 759))
        c.line(h, S.ink, 10)
        c.sheet(disc(330, 515, 24), S.vermilion, lift: 0.4); c.sheet(disc(694, 759, 24), S.vermilion, lift: 0.4)
        c.sheet(rrect(a.x - 28, a.y - 28, 56, 56, 8), S.ink, lift: 0.4)
    },

    Icon(slug: "work", title: "Work", back: S.ink, front: S.ink.lighter(0.06), pocket: skyline([600, 520, 640, 560, 690, 610, 540, 650], from: L, to: R)) { c in
        c.sheet(Folder.well, S.butter)
        c.sheet(disc(352, 392, 92), S.tangerine)
        c.sheet(skyline([430, 520, 360, 480, 300, 430, 380, 500, 440], from: L, to: R), S.sky)
        c.sheet(skyline([520, 450, 560, 490, 420, 540, 350, 560, 480, 520], from: L, to: R), S.cobalt)
    } over: { c in
        guard c.px >= 48 else { return }
        var d = Dice(12)
        let tops: [CGFloat] = [600, 520, 640, 560, 690, 610, 540, 650]
        for (i, t) in tops.enumerated() {
            let x = L + CGFloat(i) * 117.5 + 25
            for r in 0..<3 { for q in 0..<2 where d.roll(0...1) > 0.38 {
                let y = t + 36 + CGFloat(r) * 52
                if y < 780 { c.print(rrect(x + CGFloat(q) * 42, y, 26, 30, 4), S.butter) }
            } }
        }
    },

    Icon(slug: "finance", title: "Finance", back: S.forest.darker(0.2), front: S.forest,
         pocket: pocket(curve: { x in let t = (x - L) / (R - L); return 730 - 90 * t * t })) { c in
        c.sheet(Folder.well, S.mint)
        for (i, n) in [3, 5, 7, 9].enumerated() {
            let x = 112 + CGFloat(i) * 206
            for j in 0..<n { c.sheet(rrect(x + (j % 3 == 1 ? 7 : j % 3 == 2 ? -5 : 0), 700 - CGFloat(j) * 50, 180, 48, 18), j % 2 == 0 ? S.marigold : S.butter, lift: 0.35) }
            if c.px >= 128 { for j in 0..<n { // reeded coin edges
                let y = 700 - CGFloat(j) * 50, dx: CGFloat = j % 3 == 1 ? 7 : j % 3 == 2 ? -5 : 0
                for q in 0..<11 { c.print(rrect(x + dx + 23 + CGFloat(q) * 13, y + 12, 4, 25, 2), S.cocoa, 0.22) }
            } }
        }
    },

    Icon(slug: "research", title: "Research", back: S.teal.darker(0.25), front: S.teal,
         pocket: pocket(curve: { 668 + 40 * sin($0 / 130 + 2.2) + 16 * sin($0 / 57) })) { c in
        c.sheet(Folder.well, S.lagoon)
        let k = [S.lagoon.mix(S.mint, 0.5), S.mint, S.mint.mix(S.butter, 0.6), S.butter, S.marigold, S.tangerine, S.vermilion]
        for (i, ink) in k.enumerated() { c.sheet(contour(pt(560 + CGFloat(i) * 8, 452 - CGFloat(i) * 6), 420 - CGFloat(i) * 62, CGFloat(i) * 0.22), ink, lift: 0.8) }
    },

    // MARK: media

    Icon(slug: "pictures", title: "Pictures", back: S.plum.darker(0.2), front: S.plum,
         pocket: pocket([(L, 660, 20), (190, 560, 26), (330, 680, 22), (610, 500, 30), (800, 660, 22), (890, 610, 20), (R, 680, 10)])) { c in
        c.sheet(Folder.well, S.blush)
        c.sheet(disc(672, 392, 118), S.vermilion)
        c.sheet(poly([(0, 520, 0), (300, 330, 30), (470, 480, 20), (560, 430, 20), (760, 560, 20), (1040, 420, 0), (1040, 900, 0), (0, 900, 0)]), S.rose)
        c.sheet(poly([(0, 480, 0), (120, 470, 20), (330, 600, 20), (470, 500, 26), (640, 600, 20), (860, 470, 28), (1040, 620, 0), (1040, 900, 0), (0, 900, 0)]), S.berry)
    },

    Icon(slug: "music", title: "Music", back: S.berry.darker(0.35), front: S.vermilion,
         pocket: bars([560, 640, 500, 430, 590, 660, 480, 560, 640, 600], base: 700)) { c in
        c.sheet(Folder.well, S.plum)
        c.sheet(bars([470, 380, 330, 290, 350, 480, 330, 290, 420, 500], base: 700), S.butter)
        c.sheet(bars([600, 500, 410, 390, 470, 560, 390, 440, 520, 580], base: 700, shift: 0), S.tangerine)
    },

    Icon(slug: "movies", title: "Movies", back: S.berry.darker(0.45), front: S.ink, pocket: seats(612, 0)) { c in
        c.sheet(Folder.well, S.night)
        c.glow(pt(512, 420), 560, S.butter, 0.4)
        c.sheet(rrect(200, 286, 624, 350, 16), S.cream)
        if c.fine {
            c.line(disc(512, 432, 112), S.stone, 8); c.line(disc(512, 432, 84), S.stone, 5)
            let m = CGMutablePath(); m.move(to: pt(226, 432)); m.addLine(to: pt(798, 432)); m.move(to: pt(512, 300)); m.addLine(to: pt(512, 600)); c.line(m, S.stone, 5)
        }
        for side in [0, 1] as [CGFloat] {
            for (i, w) in [232, 168, 104].enumerated() {
                let w = CGFloat(w), x = side == 0 ? 40 : 984 - w
                c.sheet(poly([(x, 180, 0), (x + w, 180, 0), (x + (side == 0 ? w - 46 : w), 900, 0), (x + (side == 0 ? 0 : 46), 900, 0)]), i % 2 == 0 ? S.vermilion : S.berry, lift: 0.7)
            }
        }
        c.sheet(seats(540, 78), S.plum)
    },

    Icon(slug: "games", title: "Games", back: S.plum.darker(0.25), front: S.cobalt, pocket: blocks([6, 6, 5, 7, 7, 7, 6, 5, 5, 6])) { c in
        c.sheet(Folder.well, S.night)
        func cells(_ a: [(Int, Int)], _ k: Ink) { for (x, y) in a { c.sheet(rrect(L + CGFloat(x) * 94 + 2, 230 + CGFloat(y) * 78 - 20, 90, 78, 14), k, lift: 0.4) } }
        cells([(0, 4), (0, 5), (1, 5), (1, 4)], S.butter); cells([(2, 4), (2, 3), (3, 4), (3, 5), (3, 6)], S.rose)
        cells([(7, 4), (8, 4), (8, 3), (9, 4), (9, 5)], S.mint); cells([(6, 5), (6, 4), (5, 6), (4, 6)], S.tangerine)
        cells([(4, 1), (5, 1), (6, 1), (5, 2)], S.vermilion)
    },

    Icon(slug: "books", title: "Books", back: S.cocoa, front: S.kraft,
         pocket: pocket([(L, 612, 52), (360, 612, 24), (410, 676, 40), (614, 676, 40), (664, 612, 24), (R, 612, 52)])) { c in
        let b: [(CGFloat, CGFloat, Ink, Ink)] = [(96, 300, S.vermilion, S.butter), (78, 350, S.cream, S.berry), (112, 264, S.teal, S.mint), (70, 320, S.marigold, S.cocoa), (100, 286, S.ink, S.rose), (84, 362, S.rose, S.plum), (106, 276, S.leaf, S.cream)]
        var x: CGFloat = 92
        for (w, y, k, m) in b {
            c.sheet(rrect(x, y, w, 700, 14), k); c.print(rrect(x, y + 44, w, 22, 0), m); if c.fine { c.print(rrect(x, y + 78, w, 9, 0), m); c.print(rrect(x + w / 2 - 13, y + 130, 26, 110, 13), m, 0.9) }
            x += w + 7
        }
        c.sheet(rrect(806, 330, 88, 700, 14).turned(11, about: pt(850, 800)), S.cobalt)
        c.print(rrect(806, 380, 88, 24, 0).turned(11, about: pt(850, 800)), S.butter)
    },

    Icon(slug: "art", title: "Art", back: S.ink, front: S.rose, pocket: pocket(curve: { 668 + 26 * sin($0 / 75) })) { c in
        let k = [S.vermilion, S.marigold, S.butter, S.leaf, S.lagoon, S.cobalt, S.lilac], h: [CGFloat] = [330, 268, 352, 290, 262, 340, 300]
        for (i, ink) in k.enumerated() {
            let x = 86 + CGFloat(i) * 122, y = h[i], w: CGFloat = 114
            let cone = CGMutablePath()
            cone.move(to: pt(x + w / 2 - 8, y)); cone.addLine(to: pt(x + w / 2 + 8, y)); cone.addLine(to: pt(x + w, y + 150)); cone.addLine(to: pt(x + w, 900)); cone.addLine(to: pt(x, 900)); cone.addLine(to: pt(x, y + 150)); cone.closeSubpath()
            c.sheet(cone, S.cream.mix(S.kraft, 0.35))
            c.clipped(cone) {
                c.print(CGPath(rect: CGRect(x: x, y: y, width: w, height: 56), transform: nil), ink)
                let b = CGMutablePath(); b.move(to: pt(x, 900)); b.addLine(to: pt(x, y + 150))
                for j in 0..<3 { let q = x + CGFloat(j) * w / 3; b.addQuadCurve(to: pt(q + w / 3, y + 150), control: pt(q + w / 6, y + 112)) }
                b.addLine(to: pt(x + w, 900)); b.closeSubpath()
                c.print(b, ink); c.print(CGPath(rect: CGRect(x: x + w / 3, y: y + 134, width: w / 3, height: 800), transform: nil), ink.lighter(0.28))
                c.print(CGPath(rect: CGRect(x: x + w * 2 / 3, y: y + 150, width: w / 3, height: 800), transform: nil), ink.darker(0.16))
            }
        }
    },

    // MARK: life

    Icon(slug: "home", title: "Home", back: S.night, front: S.teal,
         pocket: gables([(42, 300, 600), (300, 620, 520), (620, 982, 620)], wall: 720)) { c in
        c.sheet(Folder.well, S.ink)
        c.sheet(disc(800, 336, 60), S.butter)
        c.sheet(pocket(curve: { 440 + 62 * sin($0 / 165 + 1.2) }), S.cobalt)
        c.sheet(joined([gables([(-20, 200, 490), (200, 440, 380), (440, 700, 470), (700, 1000, 430)], wall: 590), rrect(370, 380, 46, 160, 4)]), S.vermilion)
        for (x, y) in [(296, 500), (826, 540), (546, 580)] as [(CGFloat, CGFloat)] { c.print(rrect(x, y, 48, 60, 6), S.butter) }
    } over: { c in
        for (x, y) in [(146, 716), (430, 664), (772, 730)] as [(CGFloat, CGFloat)] {
            c.glow(pt(x + 30, y + 36), 110, S.butter, 0.5)
            c.hole(rrect(x, y, 62, 74, 8), S.butter, depth: 0.4)
            if c.fine { c.print(rrect(x + 28, y, 6, 74, 0), c.pocketInk); c.print(rrect(x, y + 34, 62, 6, 0), c.pocketInk) }
        }
    },

    Icon(slug: "family", title: "Family", back: S.teal, front: S.vermilion, pocket: dolls(4, top: 400, from: L, to: R)) { c in
        c.sheet(Folder.well, S.mint)
        c.sheet(dolls(4, top: 262, from: L - 117.5, to: R - 117.5), S.cream)
    },

    Icon(slug: "health", title: "Health", back: S.berry.darker(0.3), front: S.berry, pocket: pulse(660)) { c in
        c.sheet(Folder.well, S.cream)
        c.sheet(pulse(450, 0.62), S.blush); c.sheet(pulse(520, 0.74), S.rose); c.sheet(pulse(590, 0.87), S.vermilion.mix(S.rose, 0.35))
    },

    Icon(slug: "food", title: "Food", back: S.forest, front: S.leaf, pocket: pocket(flat: 628)) { c in
        c.sheet(Folder.well, S.butter)
        c.sheet(leafShape(pt(760, 560), 330, -38), S.forest); c.sheet(leafShape(pt(250, 560), 300, 215), S.leaf.darker(0.2))
        citrus(c, pt(512, 652), 372, S.tangerine, S.marigold)
    },

    Icon(slug: "travel", title: "Travel", back: S.cobalt.darker(0.3), front: S.ink.mix(S.cobalt, 0.35), pocket: waves(716, 30, 188, 0.2)) { c in
        c.sheet(Folder.well, S.blush)
        c.sheet(disc(262, 400, 88), S.tangerine)
        c.sheet(waves(540, 18, 156, 1.1), S.mint)
        c.sheet(rrect(552, 262, 16, 340, 6), S.cocoa, lift: 0.5)
        let sail = CGMutablePath(); sail.move(to: pt(578, 268)); sail.addQuadCurve(to: pt(782, 548), control: pt(760, 400)); sail.addLine(to: pt(578, 548)); sail.closeSubpath()
        let jib = CGMutablePath(); jib.move(to: pt(542, 308)); jib.addQuadCurve(to: pt(412, 548), control: pt(440, 440)); jib.addLine(to: pt(542, 548)); jib.closeSubpath()
        c.sheet(sail, S.cream); c.sheet(jib, S.butter)
        c.sheet(poly([(380, 568, 12), (806, 568, 12), (730, 680, 40), (450, 680, 40)]), S.vermilion)
        c.sheet(waves(634, 24, 172, 2.4), S.lagoon)
    },

    Icon(slug: "garden", title: "Garden", back: S.forest.darker(0.2), front: S.tangerine.mix(S.vermilion, 0.35), pocket: pocket(flat: 640, 26)) { c in
        c.sheet(Folder.well, S.mist)
        for (x, l, a, k) in [(200, 380, -118, S.forest), (830, 380, -62, S.forest), (340, 380, -106, S.leaf), (700, 380, -72, S.leaf), (120, 300, -140, S.leaf), (900, 300, -40, S.leaf)] as [(CGFloat, CGFloat, CGFloat, Ink)] {
            c.sheet(leafShape(pt(x, 700), l, a), k)
        }
        for (x, y, k) in [(270, 400, S.butter), (512, 346, S.vermilion), (756, 410, S.berry)] as [(CGFloat, CGFloat, Ink)] {
            c.sheet(rrect(x - 11, y + 60, 22, 500, 8), S.forest, lift: 0.6); tulip(c, pt(x, y), k)
        }
    } over: { c in
        c.sheet(poly([(20, 640, 0), (1004, 640, 0), (1004, 722, 0), (20, 722, 0)]), c.pocketInk.mix(S.tangerine, 0.3), lift: 0.8)
    },

    Icon(slug: "pets", title: "Pets", back: S.teal, front: S.lagoon, pocket: pocket(flat: 640)) { c in
        c.sheet(Folder.well, S.mint)
        let tail = CGMutablePath(); tail.move(to: pt(800, 760)); tail.addCurve(to: pt(842, 330), control1: pt(960, 640), control2: pt(760, 480))
        c.sheet(tail.stroked(64), S.tangerine)
        let ears = [poly([(302, 470, 0), (314, 258, 26), (500, 400, 20), (420, 520, 0)]), poly([(722, 470, 0), (710, 258, 26), (524, 400, 20), (604, 520, 0)])]
        c.sheet(joined([rrect(288, 352, 448, 420, 190)] + ears), S.tangerine)
        c.print(poly([(344, 400, 6), (346, 314, 14), (412, 366, 10)]), S.rose); c.print(poly([(680, 400, 6), (678, 314, 14), (612, 366, 10)]), S.rose)
        for dx in [-52, 0, 52] as [CGFloat] { c.print(rrect(512 + dx - 13, 360, 26, dx == 0 ? 104 : 74, 13), S.cocoa, 0.85) }
        for x in [418, 606] as [CGFloat] { c.print(disc(x, 510, c.tiny ? 40 : 34), S.night); if c.fine { c.print(disc(x + 11, 498, 11), S.cream) } }
        c.print(poly([(486, 560, 8), (538, 560, 8), (512, 592, 8)]), S.berry)
        if c.fine { for s in [-1, 1] as [CGFloat] { for d in [0, 1] as [CGFloat] { let w = CGMutablePath(); w.move(to: pt(512 + s * 120, 574 + d * 22)); w.addLine(to: pt(512 + s * 262, 556 + d * 46)); c.line(w, S.cream, 7) } } }
    } over: { c in
        for x in [352, 560] as [CGFloat] {
            c.sheet(rrect(x, 592, 112, 130, 54), S.tangerine)
            if c.fine { for q in [38, 74] as [CGFloat] { c.print(rrect(x + q - 3, 680, 7, 32, 3), S.cocoa, 0.7) } }
        }
    },

    Icon(slug: "notes", title: "Notes", back: S.marigold.darker(0.12), front: S.butter, pocket: torn(632, 5)) { c in
        c.sheet(rrect(120, 262, 784, 640, 20), S.cream)
        if c.fine { for i in 0..<5 { c.print(rrect(120, 346 + CGFloat(i) * 66, 784, 5, 0), S.sky) }; c.print(rrect(212, 262, 6, 640, 0), S.rose) }
        for (j, e) in [(0, 800), (1, 700), (2, 830)] as [(CGFloat, CGFloat)] {
            let y = 326 + j * (c.tiny ? 100 : 66), s = CGMutablePath(); s.move(to: pt(256, y))
            var x: CGFloat = 256, i = 0
            var d = Dice(UInt64(j) + 3)
            while x < e { let w = d.roll(22...44), h = d.roll(16...40); s.addQuadCurve(to: pt(x + w, y), control: pt(x + w / 2, y + (i % 2 == 0 ? -h : h * 0.6))); x += w; i += 1 }
            c.line(s, S.ink, c.tiny ? 26 : 11)
        }
        c.sheet(torn(600, 9), S.cream, lift: 0.9)
    },

    Icon(slug: "ideas", title: "Ideas", back: S.night, front: S.plum, pocket: pocket(flat: 650)) { c in
        c.sheet(Folder.well, S.ink)
        c.glow(pt(512, 390), 480, S.marigold, 0.75)
        for (i, y) in [470, 450, 410, 462, 446].enumerated() where i != 2 { match(c, 168 + CGFloat(i) * 172, CGFloat(y), S.vermilion) }
        match(c, 512, 470, S.cocoa)
        c.sheet(flame(pt(512, 520), 104, 270), S.tangerine); c.sheet(flame(pt(512, 516), 66, 170), S.butter, lift: 0.5)
    } over: { c in
        c.print(CGPath(rect: CGRect(x: 0, y: 742, width: 1024, height: 62), transform: nil), S.night, 0.85)
        if c.px >= 128 { var d = Dice(4); for _ in 0..<420 { c.print(disc(d.roll(42...982), d.roll(746...800), d.roll(1...2.6)), S.lilac, 0.4) } }
    },

    Icon(slug: "someday", title: "Someday", back: S.night, front: S.plum,
         pocket: pocket(curve: { 660 + 70 * sin($0 / 210 + 0.6) })) { c in
        c.sheet(Folder.well, S.ink)
        c.glow(pt(610, 400), 330, S.lilac, 0.45)
        c.sheet(disc(610, 396, 134).subtracting(disc(666, 360, 118)), S.butter)
        if c.px >= 48 { for (x, y, r) in [(180, 330, 13), (300, 430, 9), (410, 300, 10), (820, 310, 12), (890, 430, 9)] as [(CGFloat, CGFloat, CGFloat)] { c.print(star(pt(x, y), r * 2), S.cream) } }
        c.sheet(pocket(curve: { 560 + 46 * sin($0 / 170 + 3.4) }), S.lilac)
        c.sheet(pocket(curve: { 612 + 56 * sin($0 / 190 + 5.2) }), S.lilac.mix(S.plum, 0.55))
    },
] + plains

/// Undecorated folders: one stock outside, a second colour lining the inside.
let plains: [Icon] = ([
    ("vermilion", S.vermilion, S.blush), ("marigold", S.marigold, S.cream), ("leaf", S.leaf, S.butter), ("lagoon", S.lagoon, S.mint),
    ("cobalt", S.cobalt, S.rose), ("plum", S.plum, S.tangerine), ("cream", S.cream, S.vermilion), ("graphite", S.graphite, S.butter),
] as [(String, Ink, Ink)]).map { n, ink, lining in
    Icon(slug: "plain-\(n)", title: "Plain \(n.capitalized)", back: ink.darker(0.2), front: ink, pocket: pocket(flat: 330)) { c in
        c.sheet(rrect(78, 250, 868, 600, 34), lining)
    }
}

/// A folder holding the user's own picture, cropped to fill the space behind the pocket.
func pictureFolder(_ image: CGImage?, back: Ink = S.cobalt.darker(0.2), front: Ink = S.cobalt) -> Icon {
    Icon(slug: "your-picture", title: "Your Picture", back: back, front: front, pocket: pocket(flat: 640)) { c in
        c.sheet(Folder.well, S.cream)
        let frame = CGRect(x: 66, y: 234, width: 892, height: 420)
        guard let image else {
            c.line(rrect(400, 428, 224, 14, 7), S.stone, 14); c.line(rrect(505, 323, 14, 224, 7), S.stone, 14)
            return
        }
        let w = CGFloat(image.width), h = CGFloat(image.height), k = max(frame.width / w, frame.height / h)
        c.clipped(Folder.well) {
            c.ctx.translateBy(x: 0, y: 2 * frame.midY); c.ctx.scaleBy(x: 1, y: -1) // images are stored bottom-up
            c.ctx.draw(image, in: CGRect(x: frame.midX - w * k / 2, y: frame.midY - h * k / 2, width: w * k, height: h * k))
        }
    }
}

// MARK: cut shapes

private func chute(_ y: CGFloat, _ d: CGFloat) -> [(CGFloat, CGFloat, CGFloat)] {
    [(L, y, 52), (512 - d, y, 30), (512, y + d, 34), (512 + d, y, 30), (R, y, 52)]
}

private func window(_ c: Canvas, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ k: Ink) {
    let p = rrect(x, y, w, h, 34)
    c.sheet(p, k, lift: 1.2)
    c.clipped(p) { c.print(CGPath(rect: CGRect(x: x, y: y + 76, width: w, height: 6), transform: nil), k.darker(0.35), 0.5) }
    for (i, d) in [S.vermilion, S.marigold, S.leaf].enumerated() { c.print(disc(x + 46 + CGFloat(i) * 46, y + 40, 15), d) }
}

private func keyhole(_ o: CGPoint, _ s: CGFloat) -> CGPath {
    let r: CGFloat = 138
    let head = disc(o.x, o.y - 70, r)
    let skirt = poly([(o.x - 58, o.y - 20, 0), (o.x + 58, o.y - 20, 0), (o.x + 118, o.y + 224, 26), (o.x - 118, o.y + 224, 26)])
    return head.union(skirt).scaled(s, about: pt(o.x, o.y - 40))
}

private func puffs(_ d: [(CGFloat, CGFloat, CGFloat)], _ base: CGFloat) -> CGPath {
    joined([pocket(flat: base, 0)] + d.map { disc($0.0, $0.1, $0.2) }).intersection(rrect(L, 0, R - L, Folder.bottom, 56))
}

private func skyline(_ tops: [CGFloat], from a: CGFloat, to b: CGFloat) -> CGPath {
    let w = (b - a) / CGFloat(tops.count)
    var v: [(CGFloat, CGFloat, CGFloat)] = []
    for (i, t) in tops.enumerated() { v.append((a + CGFloat(i) * w, t, 8)); v.append((a + CGFloat(i + 1) * w, t, 8)) }
    return pocket(v)
}

private func contour(_ o: CGPoint, _ r: CGFloat, _ ph: CGFloat) -> CGPath {
    let p = CGMutablePath()
    for i in 0..<180 {
        let a = CGFloat(i) / 180 * 2 * .pi
        let q = r * (1 + 0.10 * sin(2 * a + 0.8 + ph) + 0.075 * sin(3 * a + 2 - ph) + 0.035 * sin(5 * a + ph * 2))
        let v = pt(o.x + cos(a) * q * 1.18, o.y + sin(a) * q * 0.62)
        i == 0 ? p.move(to: v) : p.addLine(to: v)
    }
    p.closeSubpath(); return p
}

private func bars(_ tops: [CGFloat], base: CGFloat, shift: CGFloat = 0) -> CGPath {
    let n = CGFloat(tops.count), gap: CGFloat = 18, w = (R - L - gap * (n - 1)) / n
    return joined([pocket(flat: base, 0)] + tops.enumerated().map { rrect(L + shift + CGFloat($0) * (w + gap), $1, w, 800 - $1, w / 2) })
}

private func seats(_ y: CGFloat, _ shift: CGFloat) -> CGPath {
    let w: CGFloat = 148, gap: CGFloat = 10
    let s = stride(from: L - 4 - shift, to: R, by: w + gap).map { rrect($0, y, w, 260, 52) }
    return joined([pocket(flat: y + 92, 0)] + s).intersection(CGPath(rect: CGRect(x: L, y: 0, width: R - L, height: 1000), transform: nil))
}

private func blocks(_ rows: [Int]) -> CGPath {
    let w = (R - L) / CGFloat(rows.count)
    var v: [(CGFloat, CGFloat, CGFloat)] = []
    for (i, r) in rows.enumerated() {
        let y = 210 + CGFloat(r) * 78
        if i == 0 || rows[i - 1] != r { v.append((L + CGFloat(i) * w, y, 10)) }
        if i == rows.count - 1 || rows[i + 1] != r { v.append((L + CGFloat(i + 1) * w, y, 10)) }
    }
    return pocket(v)
}

private func gables(_ h: [(CGFloat, CGFloat, CGFloat)], wall: CGFloat) -> CGPath {
    var v: [(CGFloat, CGFloat, CGFloat)] = []
    for (a, b, t) in h { let e = min(wall, t + (b - a) * 0.42); v += [(a, e, 4), ((a + b) / 2, t, 10), (b, e, 4)] }
    return pocket(v)
}

private func dolls(_ n: Int, top: CGFloat, from a: CGFloat, to b: CGFloat) -> CGPath {
    let w = (b - a) / CGFloat(n)
    var parts = [pocket(flat: top + 310, 0)]
    for i in -1...n {
        let x = a + (CGFloat(i) + 0.5) * w
        parts.append(disc(x, top + 52, 56))
        parts.append(poly([(x - 30, top + 98, 10), (x + 30, top + 98, 10), (x + 100, top + 330, 0), (x - 100, top + 330, 0)]))
        let arm = CGMutablePath(); arm.move(to: pt(x - w / 2, top + 206)); arm.addLine(to: pt(x, top + 134)); arm.addLine(to: pt(x + w / 2, top + 206))
        parts.append(arm.stroked(34))
    }
    return joined(parts).intersection(CGPath(rect: CGRect(x: L, y: 0, width: R - L, height: 1000), transform: nil))
}

private func pulse(_ y: CGFloat, _ s: CGFloat = 1) -> CGPath {
    pocket([(L, y, 30), (300, y, 18), (352, y - 62 * s, 22), (404, y, 14), (440, y + 60 * s, 12), (520, y - 300 * s, 16), (600, y + 96 * s, 12), (644, y, 14), (706, y - 84 * s, 26), (768, y, 18), (R, y, 30)])
}

private func leafShape(_ base: CGPoint, _ len: CGFloat, _ deg: CGFloat) -> CGPath {
    let p = CGMutablePath(), w = len * 0.3
    p.move(to: base)
    p.addCurve(to: pt(base.x + len, base.y), control1: pt(base.x + len * 0.25, base.y - w * 1.2), control2: pt(base.x + len * 0.75, base.y - w))
    p.addCurve(to: base, control1: pt(base.x + len * 0.75, base.y + w), control2: pt(base.x + len * 0.25, base.y + w * 1.2))
    p.closeSubpath()
    return p.turned(deg, about: base)
}

private func citrus(_ c: Canvas, _ o: CGPoint, _ r: CGFloat, _ rind: Ink, _ pulp: Ink) {
    c.sheet(disc(o.x, o.y, r), rind); c.sheet(disc(o.x, o.y, r * 0.9), S.cream, lift: 0.4)
    let n = 10, g: CGFloat = c.tiny ? 0.07 : 0.045
    for i in 0..<n {
        let a0 = CGFloat(i) / CGFloat(n) * 2 * .pi + g, a1 = CGFloat(i + 1) / CGFloat(n) * 2 * .pi - g, m = (a0 + a1) / 2, q = r * 0.82
        let s = pt(o.x + cos(m) * r * 0.1, o.y + sin(m) * r * 0.1)
        let e = poly([(s.x, s.y, 6), (o.x + cos(a0) * q, o.y + sin(a0) * q, 22), (o.x + cos(m) * q * 1.06, o.y + sin(m) * q * 1.06, 80), (o.x + cos(a1) * q, o.y + sin(a1) * q, 22)])
        c.sheet(e, i % 2 == 0 ? pulp : pulp.mix(rind, 0.35), lift: 0.3)
    }
}

private func waves(_ y: CGFloat, _ h: CGFloat, _ len: CGFloat, _ ph: CGFloat) -> CGPath {
    // Pointed crests, round troughs: |sin| turned upside down.
    pocket(curve: { y - h + 2 * h * abs(sin($0 / len * .pi + ph)) })
}

private func tulip(_ c: Canvas, _ o: CGPoint, _ k: Ink) {
    func petal(_ dx: CGFloat, _ deg: CGFloat, _ ink: Ink) {
        let p = CGMutablePath(); p.move(to: pt(o.x, o.y + 92))
        p.addCurve(to: pt(o.x, o.y - 96), control1: pt(o.x - 96, o.y + 70), control2: pt(o.x - 70, o.y - 40))
        p.addCurve(to: pt(o.x, o.y + 92), control1: pt(o.x + 70, o.y - 40), control2: pt(o.x + 96, o.y + 70)); p.closeSubpath()
        c.sheet(p.turned(deg, about: pt(o.x, o.y + 92)).moved(dx, 0), ink, lift: 0.5)
    }
    petal(0, 0, k.darker(0.2)); petal(-14, -20, k); petal(14, 20, k)
}

/// A hand-torn edge.
private func torn(_ y: CGFloat, _ seed: UInt64) -> CGPath {
    var d = Dice(seed), v: [(CGFloat, CGFloat, CGFloat)] = [(L, y + 6, 8)], x = L, q = y
    while x < R - 34 { x += d.roll(14...34); q += (y + 16 * sin(x / 120) - q) * 0.35 + d.roll(-13...13); v.append((x, q, 3)) }
    v.append((R, y, 8))
    return pocket(v)
}

private func flame(_ base: CGPoint, _ w: CGFloat, _ h: CGFloat) -> CGPath {
    let p = CGMutablePath(); p.move(to: base)
    p.addCurve(to: pt(base.x + 10, base.y - h), control1: pt(base.x - w * 1.35, base.y - h * 0.08), control2: pt(base.x - w * 0.35, base.y - h * 0.55))
    p.addCurve(to: base, control1: pt(base.x + w * 0.55, base.y - h * 0.6), control2: pt(base.x + w * 1.35, base.y - h * 0.05))
    p.closeSubpath(); return p
}

private func match(_ c: Canvas, _ x: CGFloat, _ y: CGFloat, _ head: Ink) {
    c.sheet(rrect(x - 25, y, 50, 500, 4), S.kraft.lighter(0.3)); c.sheet(rrect(x - 37, y - 62, 74, 112, 37), head, lift: 0.6)
}

private func star(_ o: CGPoint, _ r: CGFloat) -> CGPath {
    poly((0..<8).map { i in let a = CGFloat(i) * .pi / 4, q = i % 2 == 0 ? r : r * 0.34; return (o.x + cos(a) * q, o.y + sin(a) * q) })
}
