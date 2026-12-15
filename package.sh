#!/bin/zsh
# Builds Deckle.app (Apple silicon and Intel) and Deckle.dmg.
set -e
cd "${0:A:h}"
VERSION=${VERSION:-1.0}
WORK=${DECKLE_WORK:-$PWD/.build}
for arch in arm64 x86_64; do
  swift build -c release --triple $arch-apple-macosx13.0 --scratch-path "$WORK/$arch" --product deckle
done
mkdir -p "$WORK"
lipo -create "$WORK/arm64/release/deckle" "$WORK/x86_64/release/deckle" -output "$WORK/deckle"

STAGE="$WORK/stage"; APP="$STAGE/Deckle.app"
rm -rf "$STAGE"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$WORK/deckle" "$APP/Contents/MacOS/Deckle"
"$WORK/deckle" appicon "$APP/Contents/Resources/Deckle.icns"
cat > "$APP/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Deckle</string>
  <key>CFBundleDisplayName</key><string>Deckle</string>
  <key>CFBundleIdentifier</key><string>local.deckle.app</string>
  <key>CFBundleExecutable</key><string>Deckle</string>
  <key>CFBundleIconFile</key><string>Deckle</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSDesktopFolderUsageDescription</key><string>Deckle changes the icons of folders you choose on your Desktop.</string>
  <key>NSDocumentsFolderUsageDescription</key><string>Deckle changes the icons of folders you choose in Documents.</string>
  <key>NSDownloadsFolderUsageDescription</key><string>Deckle changes the icons of folders you choose in Downloads.</string>
  <key>NSRemovableVolumesUsageDescription</key><string>Deckle changes the icons of folders you choose on external disks.</string>
</dict></plist>
P
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
ln -s /Applications "$STAGE/Applications"
rm -f Deckle.dmg
hdiutil create -quiet -volname Deckle -srcfolder "$STAGE" -fs HFS+ -format UDZO Deckle.dmg
echo "Built $PWD/Deckle.dmg"
