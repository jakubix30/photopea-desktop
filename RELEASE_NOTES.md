# Photopea Desktop Launcher v0.1.0

Pierwsze publiczne wydanie lekkiego launchera desktopowego w **Go** dla lokalnych kopii **Photopea** na **Windows** i **Linux**.

> [!IMPORTANT]
> To wydanie zawiera **kod źródłowy launchera** (bez zasobów Photopea w repozytorium). Aby skompilować własną binarkę (~6 MB z UPX), pobierz pliki statyczne Photopea do `src-go/assets/` zgodnie z instrukcją w `README.md` i uruchom `build_single_exe.bat`.

## Co nowego w v0.1.0

- **Pojedynczy plik binarny (Go + `//go:embed`)** — lokalny serwer HTTP w pamięci RAM na losowym porcie loopback (`127.0.0.1:0`), brak okna konsoli na Windows (`-H=windowsgui`).
- **Wsparcie Windows + Linux** — automatyczne wykrywanie przeglądarek Chromium (`msedge`, `chrome`, `chromium`, `brave-browser`, `vivaldi`) i uruchamianie w odizolowanym trybie `--app` (fallback do `xdg-open` na Linuksie).
- **Kompresja UPX** — gotowy skrypt `build_single_exe.bat` buduje i kompresuje binarki dla Windows x64 i Linux x64 (~14 MB → ~6 MB).
- **Czyste flagi uruchomieniowe** — usunięto flagę `msSmartScreenProtection` (brak żółtego paska ostrzeżeń w Edge) oraz dodano blokadę popupów tłumaczenia (`--disable-translate`, `--disable-features=Translate,TranslateUI,SidePanel,OptimizationHints`).
- **Alternatywny launcher C#/.NET 10 (WebView2)** w katalogu `src/` oraz plik `photopea.desktop` dla Linuksa.

## Offline i aktualizacje

- **Rdzeń edytora działa offline** — przy uruchamianiu z `127.0.0.1:<port>` główne pliki JS/CSS/WASM ładowane są lokalnie z binarki (nawet animacje sezonowe działają z daty systemowej).
- **Brak auto-aktualizacji** — zasoby są osadzane statycznie podczas kompilacji. Instrukcja ręcznego pobrania nowszych plików znajduje się w `README.md`.
- **Funkcje chmurowe** (szablony online, dyski w chmurze, AI, Imgur/Pixabay) wymagają dostępu do internetu.

## Budowanie

```bash
cd src-go
GOOS=windows GOARCH=amd64 go build -ldflags="-H=windowsgui -s -w" -o ../Photopea_Windows.exe
GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o ../Photopea_Linux
```
