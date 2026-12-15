import SwiftUI
import UniformTypeIdentifiers

/// The app's state: which icon, which colours, which folders.
@MainActor
final class Studio: ObservableObject {
    struct Colours: Equatable { var back: Ink, front: Ink }
    struct Message: Equatable { var text: String, failed = false }

    @Published var selected = "documents"
    @Published var search = ""
    @Published var folders: [URL] = []
    @Published private(set) var colours: [String: Colours] = [:]
    @Published private(set) var picture: CGImage?
    @Published private(set) var message: Message?
    @Published private(set) var busy = false
    @Published private(set) var history: [[FolderIcon.Before]] = []
    /// Goes up whenever a folder's icon changes, so the list redraws.
    @Published private(set) var revision = 0

    private static let saved = "colours"

    init() {
        for (slug, v) in UserDefaults.standard.dictionary(forKey: Self.saved) as? [String: [Int]] ?? [:] where v.count == 2 {
            colours[slug] = Colours(back: Ink(v[0]), front: Ink(v[1]))
        }
    }

    // MARK: icons

    var subjects: [Icon] { matching(deckle.filter { !$0.slug.hasPrefix("plain-") }) }
    var plain: [Icon] { matching(plains) }

    private func matching(_ icons: [Icon]) -> [Icon] {
        let q = search.trimmingCharacters(in: .whitespaces)
        return (q.isEmpty ? icons : icons.filter { $0.title.localizedCaseInsensitiveContains(q) }).map(styled)
    }

    private func original(_ slug: String) -> Icon {
        slug == "your-picture" ? pictureFolder(picture) : deckle.first { $0.slug == slug } ?? deckle[0]
    }

    private func styled(_ icon: Icon) -> Icon {
        guard let c = colours[icon.slug] else { return icon }
        var i = icon; i.back = c.back; i.front = c.front
        return i
    }

    var pictureIcon: Icon { styled(pictureFolder(picture)) }
    var current: Icon { styled(original(selected)) }
    var recoloured: Bool { colours[selected] != nil }
    /// An empty picture folder is not something you would want to apply.
    var ready: Bool { selected != "your-picture" || picture != nil }

    func setColours(back: Ink? = nil, front: Ink? = nil) {
        let now = current
        let next = Colours(back: back ?? now.back, front: front ?? now.front)
        guard next != Colours(back: now.back, front: now.front) else { return }
        colours[selected] = next; save()
    }

    func originalColours() { colours[selected] = nil; save() }

    private func save() {
        UserDefaults.standard.set(colours.mapValues { [$0.back.hex, $0.front.hex] }, forKey: Self.saved)
    }

    // MARK: folders

    func add(_ urls: [URL]) {
        let good = urls.map(\.standardizedFileURL).filter(FolderIcon.isFolder)
        for u in good where !folders.contains(u) { folders.append(u) }
        message = good.count < urls.count ? Message(text: "Only folders can be added.", failed: true) : nil
    }

    func chooseFolders() {
        let p = NSOpenPanel()
        p.canChooseDirectories = true; p.canChooseFiles = false; p.allowsMultipleSelection = true
        p.prompt = "Add"; p.message = "Choose the folders you want to change."
        if p.runModal() == .OK { add(p.urls) }
    }

    func apply() { change(folders, to: current) }
    func restore() { change(folders, to: nil) }

    /// Used when folders are dropped straight onto an icon.
    func apply(_ icon: Icon, to urls: [URL]) {
        selected = icon.slug
        add(urls)
        guard ready else { message = Message(text: "Choose a picture first.", failed: true); return }
        change(urls.map(\.standardizedFileURL).filter(FolderIcon.isFolder), to: current)
    }

    private func change(_ urls: [URL], to icon: Icon?) {
        guard !urls.isEmpty, !busy else { return }
        busy = true; message = nil
        Task {
            var image: NSImage?
            if let icon { image = await Task.detached(priority: .userInitiated) { FolderIcon.image(icon) }.value }
            var done: [FolderIcon.Before] = [], failed: [URL] = []
            for u in urls {
                let before = FolderIcon.remember(u)
                do { try FolderIcon.set(image, on: u); done.append(before) } catch { failed.append(u) }
            }
            if !done.isEmpty { history.append(done) }
            finish(failed, ok: icon.map { "\($0.title) applied to \(count(done.count))." } ?? "Standard icon restored on \(count(done.count)).")
        }
    }

    func undo() {
        guard !busy, let last = history.popLast() else { return }
        var failed: [URL] = []
        for b in last { do { try FolderIcon.set(b.image, on: b.url) } catch { failed.append(b.url) } }
        finish(failed, ok: "Undone on \(count(last.count)).")
    }

    private func finish(_ failed: [URL], ok: String) {
        busy = false; revision += 1
        message = failed.isEmpty ? Message(text: ok)
            : Message(text: "macOS wouldn’t change \(failed.map { "“\($0.lastPathComponent)”" }.joined(separator: ", ")). Check that you can edit it.", failed: true)
    }

    private func count(_ n: Int) -> String { n == 1 ? "1 folder" : "\(n) folders" }

    // MARK: picture and export

    func choosePicture() {
        let p = NSOpenPanel()
        p.allowedContentTypes = [.image]; p.prompt = "Use Picture"
        if p.runModal() == .OK, let u = p.url { usePicture(u) }
    }

    func usePicture(_ url: URL) {
        let options = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
                       kCGImageSourceThumbnailMaxPixelSize: 2048] as CFDictionary
        guard let s = CGImageSourceCreateWithURL(url as CFURL, nil), let i = CGImageSourceCreateThumbnailAtIndex(s, 0, options) else {
            message = Message(text: "“\(url.lastPathComponent)” isn’t a picture Deckle can open.", failed: true); return
        }
        picture = i; selected = "your-picture"; message = nil
    }

    func export() {
        let icon = current, p = NSSavePanel()
        p.allowedContentTypes = [.png, .icns]; p.nameFieldStringValue = icon.title
        guard p.runModal() == .OK, let u = p.url else { return }
        do {
            if u.pathExtension.lowercased() == "icns" { try writeICNS(icon, to: u.path) } else { try writePNG(icon.draw(1024), u.path) }
            message = Message(text: "Saved \(u.lastPathComponent).")
        } catch { message = Message(text: "Couldn’t save there. Try another location.", failed: true) }
    }

    /// Changes whenever the drawing would.
    func key(_ i: Icon) -> String {
        "\(i.slug)-\(i.back.hex)-\(i.front.hex)-\(i.slug == "your-picture" ? picture.map { "\(ObjectIdentifier($0).hashValue)" } ?? "none" : "")"
    }
}
