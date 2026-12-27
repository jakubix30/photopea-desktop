package main

import (
	"context"
	"embed"
	"fmt"
	"io/fs"
	"mime"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"
)

//go:embed assets/*
var assetsFS embed.FS

func init() {
	mime.AddExtensionType(".wasm", "application/wasm")
	mime.AddExtensionType(".js", "application/javascript")
	mime.AddExtensionType(".css", "text/css")
	mime.AddExtensionType(".json", "application/json")
	mime.AddExtensionType(".png", "image/png")
	mime.AddExtensionType(".webp", "image/webp")
	mime.AddExtensionType(".svg", "image/svg+xml")
}

func isFlatpak() bool {
	if runtime.GOOS != "linux" {
		return false
	}
	_, err := os.Stat("/.flatpak-info")
	return err == nil
}

// findBrowser wykrywa przegladarke obslugujaca tryb aplikacji (--app) zaleznie od systemu operacyjnego
func findBrowser() (string, bool) {
	if runtime.GOOS == "windows" {
		candidates := []string{
			`C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`,
			`C:\Program Files\Microsoft\Edge\Application\msedge.exe`,
			`C:\Program Files\Google\Chrome\Application\chrome.exe`,
			`C:\Program Files (x86)\Google\Chrome\Application\chrome.exe`,
		}
		for _, p := range candidates {
			if _, err := os.Stat(p); err == nil {
				return p, true
			}
		}
		return "", false
	}

	// Linux / BSD: poszukiwanie przegladarek Chromium w PATH
	linuxCandidates := []string{
		"chromium",
		"chromium-browser",
		"google-chrome",
		"google-chrome-stable",
		"brave-browser",
		"brave",
		"microsoft-edge",
		"microsoft-edge-stable",
		"vivaldi",
	}

	flatpak := isFlatpak()
	for _, b := range linuxCandidates {
		if flatpak {
			if err := exec.Command("flatpak-spawn", "--host", "which", b).Run(); err == nil {
				return b, true
			}
			continue
		}
		if path, err := exec.LookPath(b); err == nil {
			return path, true
		}
	}

	return "", false
}

func main() {
	subFs, err := fs.Sub(assetsFS, "assets")
	if err != nil {
		os.Exit(1)
	}

	// Dynamiczny wolny port na loopbacku
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		os.Exit(1)
	}
	defer listener.Close()

	port := listener.Addr().(*net.TCPAddr).Port

	fileServer := http.FileServer(http.FS(subFs))
	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Cache-Control", "no-cache")

		if strings.HasSuffix(r.URL.Path, ".wasm") {
			w.Header().Set("Content-Type", "application/wasm")
		} else if strings.HasSuffix(r.URL.Path, ".js") {
			w.Header().Set("Content-Type", "application/javascript")
		} else if strings.HasSuffix(r.URL.Path, ".css") {
			w.Header().Set("Content-Type", "text/css")
		}

		fileServer.ServeHTTP(w, r)
	})

	server := &http.Server{Handler: handler}
	go func() {
		_ = server.Serve(listener)
	}()

	targetURL := fmt.Sprintf("http://127.0.0.1:%d/#", port)
	browserExe, isAppModeSupported := findBrowser()
	flatpak := isFlatpak()

	if !isAppModeSupported {
		// Domyslny otwieracz zaleznie od systemu
		var cmd *exec.Cmd
		switch runtime.GOOS {
		case "windows":
			cmd = exec.Command("cmd.exe", "/c", "start", targetURL)
		case "darwin":
			cmd = exec.Command("open", targetURL)
		default: // linux
			if flatpak {
				cmd = exec.Command("flatpak-spawn", "--host", "xdg-open", targetURL)
			} else {
				cmd = exec.Command("xdg-open", targetURL)
			}
		}
		_ = cmd.Run()
		select {}
	}

	tempProfile := filepath.Join(os.TempDir(), "Photopea_App_Profile")
	args := []string{
		"--app=" + targetURL,
		"--user-data-dir=" + tempProfile,
		"--disable-extensions",
		"--disable-background-networking",
		"--disable-sync",
		"--disable-translate",
		"--disable-features=Translate,TranslateUI,SidePanel,OptimizationHints",
		"--disable-component-update",
		"--no-first-run",
		"--no-default-browser-check",
	}

	var cmd *exec.Cmd
	if flatpak {
		spawnArgs := append([]string{"--host", browserExe}, args...)
		cmd = exec.Command("flatpak-spawn", spawnArgs...)
	} else {
		cmd = exec.Command(browserExe, args...)
	}
	_ = cmd.Run() // Blokuje do zamkniecia okna przez uzytkownika

	ctx, cancel := context.WithTimeout(context.Background(), 500*time.Millisecond)
	defer cancel()
	_ = server.Shutdown(ctx)
}
