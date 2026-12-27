# Photopea Desktop Launcher v0.1.0

First public release of the lightweight **Go** desktop launcher for running local copies of **Photopea** on **Windows** and **Linux**.

> [!IMPORTANT]
> This release contains the **launcher source code only** (proprietary Photopea assets are not included). To build your own single binary (~6 MB with UPX), place the static Photopea files in `src-go/assets/` as described in `README.md` and run `build_single_exe.bat`.

## What's New in v0.1.0

- **Single binary (Go + `//go:embed`)** — embedded in-memory HTTP server on a random loopback port (`127.0.0.1:0`), with no console window on Windows (`-H=windowsgui`).
- **Windows & Linux support** — auto-detects Chromium-based browsers (`msedge`, `chrome`, `chromium`, `brave-browser`, `vivaldi`) and launches in isolated `--app` mode (falls back to `xdg-open` on Linux).
- **UPX compression** — `build_single_exe.bat` cross-builds and compresses both Windows x64 and Linux x64 binaries (~14 MB → ~6 MB).
- **Clean browser flags** — removed `msSmartScreenProtection` (no Edge warning banner) and disabled translate popups (`--disable-translate`, `--disable-features=Translate,TranslateUI,SidePanel,OptimizationHints`).
- **Alternative C# / .NET 10 (WebView2) launcher** in `src/`, plus a `photopea.desktop` file for Linux desktops.

## Offline & Updates

- **Core editor works offline** — when served from `127.0.0.1:<port>`, core JS/CSS/WASM assets load locally from the binary (seasonal animations also run from the local system clock).
- **No auto-updates** — assets are statically embedded at build time. See `README.md` for instructions on manually updating `src-go/assets/`.
- **Cloud features** (online templates, cloud storage, AI tools, Imgur/Pixabay) require an internet connection.

## Building

```bash
cd src-go
GOOS=windows GOARCH=amd64 go build -ldflags="-H=windowsgui -s -w" -o ../Photopea_Windows.exe
GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o ../Photopea_Linux
```
