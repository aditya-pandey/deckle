# Deckle

A Mac app that gives your folders cut-paper icons. Pick one of 30 subjects or 8 plain colours, or use your own picture.

![The whole set](Preview.png)

## Download

Get **Deckle.dmg** from the [latest release](https://github.com/aditya-pandey/deckle/releases/latest), open it, and drag Deckle onto Applications.

macOS will block the app the first time, because it isn't notarized by Apple. To allow it, open
**System Settings → Privacy & Security**, scroll down, and click **Open Anyway**. You only do this once.

Requires macOS 13 or later, on Apple silicon or Intel.

## Use

- **One icon, quickly:** drag folders from Finder straight onto an icon.
- **Several folders:** drop them in the list on the right, pick an icon, and click **Apply**.
- **Change colours:** use the Folder and Pocket colour wells under the preview.
- **Use your own picture:** choose **Your Picture** at the bottom of the gallery.
- **Change your mind:** ⌘Z undoes the last change until you quit. **Restore Standard Icon** works any time.
- **Save the icon as a file:** ⌘E exports a PNG or ICNS.

macOS stores a custom icon as a hidden file named `Icon` inside the folder, about 1.5 MB. Your own files are not touched.
In a Git repository, that file shows up as untracked unless you ignore it.

## Terminal

The app is also a command-line tool:

```bash
/Applications/Deckle.app/Contents/MacOS/Deckle apply code ~/Developer
```

Run it with `list` to see every icon name, `reset <folder>` to go back to the standard icon, or `help` for everything else.

## Build it yourself

You need Apple's Command Line Tools (`xcode-select --install`). This makes `Deckle.dmg`:

```bash
./package.sh
```

The icons are drawn in code, with no image files: shapes and colours are in `Sources/deckle/Set.swift`, and the paper effect is in `Paper.swift`.
Pushing a tag such as `v1.1` builds and publishes a new release.
