// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "deckle",
    platforms: [.macOS(.v13)],
    targets: [.executableTarget(name: "deckle", path: "Sources/deckle")]
)
