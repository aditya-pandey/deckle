import SwiftUI

struct DeckleApp: App {
    @StateObject private var studio = Studio()

    var body: some Scene {
        Window("Deckle", id: "main") {
            MainView().environmentObject(studio).frame(minWidth: 860, minHeight: 620)
        }
        .defaultSize(width: 1080, height: 740)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Add Folders…") { studio.chooseFolders() }.keyboardShortcut("o")
                Button("Choose Picture…") { studio.choosePicture() }.keyboardShortcut("i")
                Divider()
                Button("Export Icon…") { studio.export() }.keyboardShortcut("e").disabled(!studio.ready)
            }
            CommandGroup(replacing: .undoRedo) {
                Button("Undo Icon Change") { studio.undo() }.keyboardShortcut("z").disabled(studio.history.isEmpty)
            }
        }
    }
}

struct MainView: View {
    @EnvironmentObject var studio: Studio

    var body: some View {
        HStack(spacing: 0) {
            Gallery()
            Divider()
            Inspector().frame(width: 300)
        }
        .searchable(text: $studio.search, prompt: "Search icons")
        .toolbar {
            ToolbarItem {
                Button { studio.undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }
                    .help("Undo the last icon change").disabled(studio.history.isEmpty)
            }
            ToolbarItem {
                Button { studio.export() } label: { Label("Export", systemImage: "square.and.arrow.up") }
                    .help("Save this icon as a PNG or ICNS file").disabled(!studio.ready)
            }
        }
    }
}

// MARK: gallery

struct Gallery: View {
    @EnvironmentObject var studio: Studio
    private let columns = [GridItem(.adaptive(minimum: 124, maximum: 170), spacing: 8)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if studio.subjects.isEmpty && studio.plain.isEmpty {
                    Text("No icons match “\(studio.search)”.").foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity).padding(.top, 120)
                }
                section("Subjects", studio.subjects)
                section("Plain", studio.plain)
                if studio.search.isEmpty { section("Your own", [studio.pictureIcon]) }
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private func section(_ title: String, _ icons: [Icon]) -> some View {
        if !icons.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.headline).padding(.leading, 8)
                LazyVGrid(columns: columns, spacing: 8) { ForEach(icons, id: \.slug) { Tile(icon: $0) } }
            }
        }
    }
}

struct Tile: View {
    @EnvironmentObject var studio: Studio
    let icon: Icon
    @State private var targeted = false

    var body: some View {
        let on = studio.selected == icon.slug
        Button {
            studio.selected = icon.slug
            if icon.slug == "your-picture" && studio.picture == nil { studio.choosePicture() }
        } label: {
            VStack(spacing: 0) {
                Art(icon: icon, points: 104)
                Text(targeted ? "Drop to apply" : icon.title).font(.callout).lineLimit(1)
                    .foregroundStyle(targeted ? Color.accentColor : .primary)
            }
            .padding(.horizontal, 6).padding(.bottom, 10).padding(.top, 2)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 12).fill(on || targeted ? Color.accentColor.opacity(0.16) : .clear))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.accentColor, lineWidth: targeted ? 2 : 0))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(icon.title).accessibilityAddTraits(on ? .isSelected : [])
        .help("Drop folders here to give them this icon")
        .dropDestination(for: URL.self) { urls, _ in studio.apply(icon, to: urls); return true } isTargeted: { targeted = $0 }
    }
}

/// Draws an icon off the main thread at exactly the size shown.
struct Art: View {
    @EnvironmentObject var studio: Studio
    @Environment(\.displayScale) private var scale
    let icon: Icon
    let points: CGFloat
    @State private var image: CGImage?

    var body: some View {
        ZStack {
            if let image { Image(decorative: image, scale: CGFloat(image.width) / points) }
        }
        .frame(width: points, height: points)
        .task(id: "\(studio.key(icon))@\(scale)") {
            let icon = icon, px = Int(points * scale)
            let drawn = await Task.detached(priority: .userInitiated) { icon.draw(px) }.value
            if !Task.isCancelled { image = drawn }
        }
    }
}

// MARK: inspector

struct Inspector: View {
    @EnvironmentObject var studio: Studio
    @State private var targeted = false

    var body: some View {
        let icon = studio.current
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 2) {
                Art(icon: icon, points: 196).padding(.vertical, -18)
                Text(icon.title).font(.title2.weight(.semibold)).padding(.top, 6)
                HStack(alignment: .bottom, spacing: 14) {
                    ForEach([64, 32, 16], id: \.self) { Art(icon: icon, points: CGFloat($0)) }
                }
                .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity).padding(.top, 14).padding(.bottom, 14)

            VStack(alignment: .leading, spacing: 8) {
                if icon.slug == "your-picture" {
                    Button(studio.picture == nil ? "Choose Picture…" : "Change Picture…") { studio.choosePicture() }
                }
                picker("Folder", colour(\.back) { studio.setColours(back: $0) })
                picker("Pocket", colour(\.front) { studio.setColours(front: $0) })
                if studio.recoloured { Button("Use Original Colours") { studio.originalColours() }.buttonStyle(.link) }
            }
            .padding(.horizontal, 20).padding(.bottom, 16)

            Divider()
            folders
        }
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
        .dropDestination(for: URL.self) { urls, _ in studio.add(urls); return true } isTargeted: { targeted = $0 }
    }

    private func picker(_ name: String, _ value: Binding<Color>) -> some View {
        HStack {
            Text(name); Spacer()
            ColorPicker(name, selection: value, supportsOpacity: false).labelsHidden()
        }
    }

    private func colour(_ path: KeyPath<Icon, Ink>, _ set: @escaping (Ink) -> Void) -> Binding<Color> {
        Binding { Color(cgColor: studio.current[keyPath: path].cg()) } set: {
            guard let c = NSColor($0).usingColorSpace(.sRGB) else { return }
            func byte(_ v: CGFloat) -> Int { Int((min(1, max(0, v)) * 255).rounded()) }
            set(Ink(byte(c.redComponent) << 16 | byte(c.greenComponent) << 8 | byte(c.blueComponent)))
        }
    }

    private var folders: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Folders").font(.headline)
                Spacer()
                if !studio.folders.isEmpty {
                    Button("Clear List") { studio.folders = [] }.buttonStyle(.link)
                    Button("Add…") { studio.chooseFolders() }.buttonStyle(.link)
                }
            }
            if studio.folders.isEmpty {
                Button { studio.chooseFolders() } label: {
                    VStack(spacing: 4) {
                        Text("Drop folders here").font(.body.weight(.medium))
                        Text("or click to choose").font(.callout).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(targeted ? Color.accentColor.opacity(0.14) : .clear))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(targeted ? Color.accentColor : .secondary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                ScrollView {
                    VStack(spacing: 2) { ForEach(studio.folders, id: \.self) { row($0) } }
                }
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.accentColor, lineWidth: targeted ? 2 : 0))
            }
            if let m = studio.message {
                Label(m.text, systemImage: m.failed ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                    .font(.callout).foregroundStyle(m.failed ? Color.red : .secondary).fixedSize(horizontal: false, vertical: true)
            }
            Button { studio.apply() } label: {
                Text(studio.folders.count > 1 ? "Apply to \(studio.folders.count) Folders" : "Apply").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent).controlSize(.large).keyboardShortcut(.defaultAction)
            .disabled(studio.folders.isEmpty || studio.busy || !studio.ready)
            Button { studio.restore() } label: { Text("Restore Standard Icon").frame(maxWidth: .infinity) }
                .controlSize(.large).disabled(studio.folders.isEmpty || studio.busy)
        }
        .padding(20).frame(maxHeight: .infinity)
    }

    private func row(_ url: URL) -> some View {
        HStack(spacing: 8) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable().frame(width: 32, height: 32).id(studio.revision)
            VStack(alignment: .leading, spacing: 0) {
                Text(url.lastPathComponent).lineLimit(1)
                Text((url.deletingLastPathComponent().path as NSString).abbreviatingWithTildeInPath)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
            }
            Spacer(minLength: 4)
            Button { studio.folders.removeAll { $0 == url } } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary) }
                .buttonStyle(.plain).help("Remove from this list").accessibilityLabel("Remove \(url.lastPathComponent) from list")
        }
        .padding(.vertical, 3)
    }
}
