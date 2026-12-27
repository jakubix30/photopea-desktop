# Photopea Desktop Launcher (Windows & Linux)

Lekki launcher desktopowy w **Go** (z opcjonalnym wariantem **C# / .NET 10 + WebView2**) do uruchamiania lokalnej kopii **Photopea** jako samodzielnej aplikacji okienkowej na **Windows** i **Linux**.

Launcher uruchamia wbudowany miniserwer HTTP w pamięci RAM na losowym porcie loopback (`127.0.0.1:<port>`), serwuje pliki osadzone w binarce przez `//go:embed assets/*` i otwiera edytor w odizolowanym oknie aplikacji (`--app`, tryb bez kart, pasków, rozszerzeń i tłumacza). Po zamknięciu okna serwer automatycznie kończy działanie.

> [!NOTE]
> **Wersja:** `v0.1.0`
>
> **Zastrzeżenie (Disclaimer):** To repozytorium zawiera **wyłącznie kod źródłowy launchera i skrypty budowania**. Nie zawiera zastrzeżonych plików ani zasobów Photopea (`src-go/assets/`, `app/` oraz gotowe binarki nie są dołączane do publicznego repozytorium). Wszystkie prawa do Photopea należą do jej autora (Ivan Kutskir).

---

## Funkcje

- **Jeden plik binarny (~6 MB po kompresji UPX)** dla Windows (`Photopea_Compressed.exe`) i Linux (`Photopea_Linux_Compressed`).
- **Osadzanie zasobów w pamięci (`//go:embed`)** — brak luźnych folderów obok pliku wykonywalnego.
- **Brak okna konsoli na Windows** (`-H=windowsgui`).
- **Dynamiczny, wolny port lokalny** (`127.0.0.1:0`) — brak konfliktów z innymi usługami.
- **Tryb bezramkowego okna (`--app`)**:
  - Windows: Edge lub Chrome.
  - Linux: `chromium`, `chromium-browser`, `google-chrome`, `brave-browser`, `microsoft-edge`, `vivaldi` (lub fallback do `xdg-open`).
- **Odchudzone flagi Chromium** — wyłączone rozszerzenia, synchronizacja, ruch w tle i popup tłumaczenia strony (`--disable-translate`, `--disable-features=Translate,TranslateUI,SidePanel,OptimizationHints`).
- **Automatyczne sprzątanie** — po zamknięciu okna proces kończy działanie i zamyka lokalny serwer.

---

## Czy to działa offline i czy się aktualizuje?

- **Rdzeń edytora działa w 100% offline.** W `index.html` zmienna `fromCDN` sprawdza `window.location.host == "www.photopea.com"`, więc przy uruchomieniu z `127.0.0.1:<port>` główne pliki (`style/*.css`, `code/ext/*`, `code/dbs/*`, `code/pp/*`, `*.wasm`) ładowane są lokalnie z wnętrza binarki.
- **Funkcje chmurowe wymagają internetu.** Opcjonalne integracje (np. szablony online, dyski w chmurze Google Drive/Dropbox, Imgur, Pixabay, funkcje AI, płatności) odwołują się do zewnętrznych serwerów.
- **Animacje sezonowe (np. śnieg)** działają również w 100% offline — kod Photopea sprawdza lokalną datę systemową (`new Date().getMonth()` / `getDate()`).
- **Brak automatycznych aktualizacji.** Pliki są zamrożone w binarce w momencie kompilacji (`//go:embed`). Aby zaktualizować Photopea, należy podmienić zawartość `src-go/assets/` i ponownie zbudować projekt.

---

## Jak uzyskać / zaktualizować pliki Photopea (`src-go/assets/`)

Aby skompilować launcher z własną lokalną kopią Photopea, utwórz katalog `src-go/assets/` i umieść w nim aktualne pliki statyczne edytora:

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

### Jak pobrać nowszą wersję danych lokalnie?

1. **Otwórz `https://www.photopea.com` w przeglądarce** i wciśnij `F12` (DevTools) → zakładka **Network** (wyłącz cache).
2. Odśwież stronę (`Ctrl+Shift+R`) i uruchom edytor — sprawdź w `index.html` aktualne nazwy głównych plików w tablicy `fls`:
   - `style/all*.css`
   - `code/ext/ext*.js`
   - `code/dbs/DBS*.js`
   - `code/pp/pp*.js`
   - (oraz pliki `*.wasm` z `code/ext/`, np. `hb.wasm`, `fribidi.wasm`).
3. Zapisz zaktualizowane pliki do odpowiednich podfolderów w `src-go/assets/` (lub użyj własnego lokalnego lustra / kopii strony).
4. **Wyłącz popup tłumaczenia w `src-go/assets/index.html`** (opcjonalnie):
   Zmień znacznik `<html>` i dodaj tagi meta w `<head>`:
   ```html
   <html lang="pl" translate="no" class="notranslate">
       <head>
           <meta charset="utf-8" />
           <meta name="google" content="notranslate" />
           <meta name="robots" content="notranslate" />
   ```
5. Upewnij się, że w `index.html` główny skrypt nadal używa lokalnej ścieżki poza domeną `www.photopea.com` (standardowo `var fromCDN = window.location.host=="www.photopea.com" && !window.location.href.endsWith("nocdn");`).
6. Przebuduj plik wykonywalny (sekcja poniżej).

---

## Kompilacja (Windows & Linux)

### Wymagania

- **Go 1.24+** (wymagane)
- **UPX** (opcjonalnie, do kompresji binarki z ~14 MB do ~6 MB)
- **windres** z MinGW/LLVM-MinGW (opcjonalnie, tylko jeśli chcesz osadzić własną ikonę `src-go/photopea.ico` w pliku `.exe`)

### Szybkie budowanie (Windows)

Po umieszczeniu plików w `src-go/assets/` uruchom:

```bat
build_single_exe.bat
```

Skrypt wygeneruje:
- `Photopea_Windows.exe` / `Photopea_Compressed.exe` (Windows x64)
- `Photopea_Linux` / `Photopea_Linux_Compressed` (Linux x64)

### Ręczna kompilacja w Go

```bash
cd src-go

# Windows x64 (bez okna konsoli)
GOOS=windows GOARCH=amd64 go build -ldflags="-H=windowsgui -s -w" -o ../Photopea_Windows.exe

# Linux x64
GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o ../Photopea_Linux

# Opcjonalna kompresja UPX
upx --best --force-overwrite ../Photopea_Windows.exe -o ../Photopea_Compressed.exe
upx --best --force-overwrite ../Photopea_Linux -o ../Photopea_Linux_Compressed
```

### Uruchomienie na Linuksie

```bash
chmod +x Photopea_Linux_Compressed
./Photopea_Linux_Compressed
```

---

## Struktura repozytorium

```text
photopea-desktop/
├── src-go/
│   ├── main.go                 # Główny launcher Go (embed + serwer HTTP + tryb --app)
│   ├── go.mod                  # Moduł Go 1.24
│   └── icon.rc                 # Opcjonalny zasób ikony dla Windows (wymaga photopea.ico)
├── src/                        # Alternatywny launcher C# (.NET 10 + WebView2)
│   ├── Form1.cs
│   ├── Form1.Designer.cs
│   ├── Program.cs
│   └── PhotopeaLauncher.csproj
├── build_single_exe.bat        # Kompilacja Windows + Linux oraz kompresja UPX
├── build.bat                   # Kompilacja launchera C#/.NET
├── photopea.desktop            # Wpis .desktop dla środowisk graficznych Linux
├── RELEASE_NOTES.md            # Opis wydania v0.1.0
└── README.md
```

---

## Licencja

Kod źródłowy launchera w tym repozytorium jest udostępniany na użytek własny / edukacyjny. **Photopea** jest znakiem towarowym i zamkniętym oprogramowaniem należącym do Ivana Kutskira — to repozytorium nie jest w żaden sposób powiązane z Photopea.
