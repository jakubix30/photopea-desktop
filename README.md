# Photopea Desktop Launcher (Windows & Linux)

A lightweight desktop launcher written in **Go** (with an optional **C# / .NET 10 + WebView2** alternative) for running a local copy of **Photopea** as a standalone app window on **Windows** and **Linux**.

The launcher starts an embedded in-memory HTTP server on a random loopback port (`127.0.0.1:<port>`), serves static assets bundled via `//go:embed assets/*`, and opens the editor in an isolated browser app window (`--app` mode — no tabs, address bar, extensions, or translate popups). When you close the window, the server shuts down automatically.

![Photopea Desktop Launcher](docs/screenshot.png)

> [!NOTE]
> **Version:** `v0.1.0`
>
> **Disclaimer:** This repository contains **only the launcher source code and build scripts**. It does not redistribute proprietary Photopea files or assets (`src-go/assets/`, `app/`, icons, and prebuilt binaries are excluded). All rights to Photopea belong to its author (Ivan Kutskir).

---

## Features

- **Single binary (~6 MB with UPX compression)** for Windows (`Photopea_Compressed.exe`) and Linux (`Photopea_Linux_Compressed`).
- **Embedded assets in memory (`//go:embed`)** — no loose folders next to the executable.
- **No console window on Windows** (`-H=windowsgui`).
- **Dynamic free loopback port** (`127.0.0.1:0`) — avoids conflicts with other local services.
- **Frameless app mode (`--app`)**:
  - Windows: Microsoft Edge or Google Chrome.
  - Linux: `chromium`, `chromium-browser`, `google-chrome`, `brave-browser`, `microsoft-edge`, `vivaldi` (falls back to `xdg-open`).
- **Slimmed-down Chromium flags** — disables extensions, sync, background networking, and translation popups (`--disable-translate`, `--disable-features=Translate,TranslateUI,SidePanel,OptimizationHints`).
- **Automatic cleanup** — closing the app window stops the embedded HTTP server cleanly.

---

## Is It Offline? Does It Auto-Update?

- **The core editor runs 100% offline.** In `index.html`, `fromCDN` checks `window.location.host == "www.photopea.com"`. When served from `127.0.0.1:<port>`, all core assets (`style/*.css`, `code/ext/*`, `code/dbs/*`, `code/pp/*`, `*.wasm`) are loaded locally from inside the binary.
- **Cloud features require internet.** Optional integrations (online templates, Google Drive/Dropbox, Imgur, Pixabay, AI features, payments) connect to external servers.
- **Seasonal animations (e.g. falling snow)** also run offline — Photopea checks your local system date (`new Date().getMonth()` / `getDate()`).
- **No auto-updates.** Assets are statically embedded at build time (`//go:embed`). To update Photopea, replace the files in `src-go/assets/` and rebuild.

---

## How to Obtain / Update Photopea Assets (`src-go/assets/`)

To build the launcher with your own local copy of Photopea, create `src-go/assets/` and place the static editor files inside:

```text
src-go/assets/
├── index.html
├── code/
│   ├── dbs/DBS*.js
│   ├── ext/ext*.js
│   ├── ext/*.wasm
│   ├── lang/*.js
│   ├── pp/pp*.js
│   └── storages/*.html
├── images/
├── img/
├── papi/
├── plugins/
├── promo/
├── rsrc/
├── style/all*.css
└── templates/
```

### Steps to Grab Updated Assets

1. **Open `https://www.photopea.com` in your browser**, press `F12` (DevTools) → **Network** tab (disable cache).
2. Hard-refresh (`Ctrl+Shift+R`) and launch the editor. Inspect `index.html` to find the current filenames inside the `fls` array:
   - `style/all*.css`
   - `code/ext/ext*.js`
   - `code/dbs/DBS*.js`
   - `code/pp/pp*.js`
   - (plus `*.wasm` files in `code/ext/`, such as `hb.wasm` and `fribidi.wasm`).
3. Save the updated files into the matching subfolders under `src-go/assets/` (or copy them from your own local mirror).
4. **Disable the browser translate popup in `src-go/assets/index.html`** (optional):
   Update `<html>` and add meta tags inside `<head>`:
   ```html
   <html lang="en" translate="no" class="notranslate">
       <head>
           <meta charset="utf-8" />
           <meta name="google" content="notranslate" />
           <meta name="robots" content="notranslate" />
   ```
5. Verify that `index.html` still avoids the CDN when not hosted on `www.photopea.com` (by default: `var fromCDN = window.location.host=="www.photopea.com" && !window.location.href.endsWith("nocdn");`).
6. Rebuild the executable (see below).

---

## Building (Windows & Linux)

### Requirements

- **Go 1.24+** (required)
- **UPX** (optional, shrinks binaries from ~14 MB to ~6 MB)
- **windres** from MinGW/LLVM-MinGW (optional, only needed to embed your own `src-go/photopea.ico` into the Windows `.exe`)

### Quick Build (Windows)

After placing your files in `src-go/assets/`, run:

```bat
build_single_exe.bat
```

This outputs:
- `Photopea_Windows.exe` / `Photopea_Compressed.exe` (Windows x64)
- `Photopea_Linux` / `Photopea_Linux_Compressed` (Linux x64)

### Manual Go Build

```bash
cd src-go

# Windows x64 (no console window)
GOOS=windows GOARCH=amd64 go build -ldflags="-H=windowsgui -s -w" -o ../Photopea_Windows.exe

# Linux x64
GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o ../Photopea_Linux

# Optional UPX compression
upx --best --force-overwrite ../Photopea_Windows.exe -o ../Photopea_Compressed.exe
upx --best --force-overwrite ../Photopea_Linux -o ../Photopea_Linux_Compressed
```

### Running on Linux

```bash
chmod +x Photopea_Linux_Compressed
./Photopea_Linux_Compressed
```

### Linux Packaging (`.deb`, `AppImage`, `Flatpak`)

All three Linux packaging scripts live under `packaging/` and read the prebuilt `Photopea_Linux_Compressed` / `Photopea_Linux` binary (or compile it automatically if `src-go/assets/` is present). Output packages are written to `dist/`.

#### `.deb` (Debian / Ubuntu / Linux Mint)

```bash
chmod +x packaging/deb/build-deb.sh
./packaging/deb/build-deb.sh
sudo dpkg -i dist/photopea-desktop_0.1.0_amd64.deb
```

#### `AppImage`

Requires [`appimagetool`](https://github.com/AppImage/appimagetool/releases) in `PATH` and `src-go/assets/promo/icon512.png`:

```bash
chmod +x packaging/appimage/build-appimage.sh
./packaging/appimage/build-appimage.sh
./dist/Photopea_Desktop-0.1.0-x86_64.AppImage
```

#### `Flatpak`

Requires `flatpak`, `flatpak-builder`, and the `org.freedesktop.Platform//24.08` runtime + SDK:

```bash
flatpak install flathub org.freedesktop.Platform//24.08 org.freedesktop.Sdk//24.08
chmod +x packaging/flatpak/build-flatpak.sh
./packaging/flatpak/build-flatpak.sh
flatpak install --user dist/Photopea_Desktop-0.1.0-x86_64.flatpak
flatpak run com.github.jakubix30.PhotopeaDesktop
```

> Inside a Flatpak sandbox, the launcher detects `/.flatpak-info` and opens the host's Chromium browser (or `xdg-open`) via `flatpak-spawn --host` using the `--talk-name=org.freedesktop.Flatpak` permission.

---

## Repository Structure

```text
photopea-desktop/
├── src-go/
│   ├── main.go                 # Main Go launcher (embed + HTTP server + --app / Flatpak mode)
│   ├── go.mod                  # Go 1.24 module
│   └── icon.rc                 # Optional Windows icon resource (requires photopea.ico)
├── packaging/
│   ├── photopea-desktop.desktop
│   ├── deb/build-deb.sh
│   ├── appimage/build-appimage.sh
│   └── flatpak/
│       ├── com.github.jakubix30.PhotopeaDesktop.yml
│       └── build-flatpak.sh
├── src/                        # Alternative C# launcher (.NET 10 + WebView2)
│   ├── Form1.cs
│   ├── Form1.Designer.cs
│   ├── Program.cs
│   └── PhotopeaLauncher.csproj
├── build_single_exe.bat        # Cross-build Windows + Linux with UPX compression
├── build.bat                   # Build script for the C#/.NET launcher
├── photopea.desktop            # Linux .desktop entry
├── RELEASE_NOTES.md            # Release notes for v0.1.0
└── README.md
```

---

## License

The launcher source code in this repository is provided for personal and educational use. **Photopea** is proprietary software and a trademark owned by Ivan Kutskir — this project is not affiliated with Photopea.
