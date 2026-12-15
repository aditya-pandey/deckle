import AppKit

let args = Array(CommandLine.arguments.dropFirst())

func fail(_ m: String) -> Never { FileHandle.standardError.write(Data((m + "\n").utf8)); exit(1) }

func find(_ name: String) -> Icon {
    if let i = deckle.first(where: { $0.slug == name.lowercased() }) { return i }
    fail("No icon called “\(name)”. Run “deckle list” to see them all.")
}

/// Contact sheet: every icon at one size on a chosen background.
func contact(_ icons: [Icon], size: Int, columns: Int, background: Ink, label: Ink, to path: String) {
    let gap = max(8, size / 7), text = size >= 96 ? 34 : 0
    let cell = size + gap, rows = (icons.count + columns - 1) / columns
    let w = columns * cell + gap, h = rows * (cell + text) + gap
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: Canvas.space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setFillColor(background.cg()); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
    NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
    for (i, icon) in icons.enumerated() {
        let x = gap + (i % columns) * cell, y = h - (i / columns + 1) * (cell + text) + text
        c.draw(icon.draw(size), in: CGRect(x: x, y: y, width: size, height: size))
        if text > 0 {
            let s = NSAttributedString(string: icon.title, attributes: [.font: NSFont.systemFont(ofSize: 17, weight: .medium), .foregroundColor: NSColor(cgColor: label.cg())!])
            s.draw(at: NSPoint(x: CGFloat(x) + (CGFloat(size) - s.size().width) / 2, y: CGFloat(y) - 14))
        }
    }
    try! writePNG(c.makeImage()!, path)
}

// Opened from Finder: show the app. Run from a terminal with a command: be a command-line tool.
let commands = ["list", "build", "sheet", "apply", "reset", "appicon", "help"]
if Bundle.main.bundleIdentifier != nil && !commands.contains(args.first ?? "") {
    DeckleApp.main()
    exit(0)
}

switch args.first {
case "appicon":
    guard args.count == 2 else { fail("deckle appicon <out.icns>") }
    try writeAppIcon(to: args[1])

case "list":
    for i in deckle { print(i.slug) }

case "build":
    let out = args.count > 1 ? args[1] : "."
    for d in ["Icons", "PNG"] { try! FileManager.default.createDirectory(atPath: "\(out)/\(d)", withIntermediateDirectories: true) }
    for icon in deckle {
        try! writePNG(icon.draw(1024), "\(out)/PNG/\(icon.title).png")
        do { try writeICNS(icon, to: "\(out)/Icons/\(icon.title).icns") } catch { fail("Could not write \(icon.title).icns") }
        print("✓ \(icon.title)")
    }

case "sheet": // deckle sheet <out.png> <size> <columns> [dark] [slug…]
    guard args.count >= 4, let size = Int(args[2]), let cols = Int(args[3]) else { fail("deckle sheet <out.png> <size> <columns> [dark] [names…]") }
    var rest = Array(args.dropFirst(4)); let dark = rest.first == "dark"; if dark { rest.removeFirst() }
    contact(rest.isEmpty ? deckle : rest.map(find), size: size, columns: cols,
            background: Ink(dark ? 0x1E1E20 : 0xF4F3F1), label: Ink(dark ? 0xE8E8EA : 0x2A2A2E), to: args[1])

case "apply":
    guard args.count >= 3 else { fail("deckle apply <icon> <folder> [more folders…]") }
    let icon = find(args[1]), image = FolderIcon.image(icon)
    for f in args.dropFirst(2) {
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: f, isDirectory: &isDir), isDir.boolValue else { fail("Not a folder: \(f)") }
        guard NSWorkspace.shared.setIcon(image, forFile: f) else { fail("macOS refused to change \(f). Check that you own it.") }
        print("✓ \(icon.title) → \(f)")
    }

case "reset":
    guard args.count >= 2 else { fail("deckle reset <folder> [more folders…]") }
    for f in args.dropFirst() {
        guard NSWorkspace.shared.setIcon(nil, forFile: f) else { fail("macOS refused to change \(f).") }
        print("✓ default icon → \(f)")
    }

default:
    print("""
    deckle — cut-paper folder icons for macOS

      deckle list                         every icon name
      deckle apply <icon> <folder>…       put an icon on one or more folders
      deckle reset <folder>…              go back to the macOS default
      deckle build [dir]                  regenerate Icons/ and PNG/
      deckle sheet <out.png> <size> <columns> [dark] [names…]
    """)
}
