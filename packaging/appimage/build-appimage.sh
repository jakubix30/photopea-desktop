#!/usr/bin/env bash
set -euo pipefail

VERSION="${VERSION:-0.1.0}"
PKG_NAME="photopea-desktop"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DIST_DIR="${ROOT_DIR}/dist"
APPDIR="${ROOT_DIR}/packaging/appimage/PhotopeaDesktop.AppDir"

BIN_SRC=""
if [[ -f "${ROOT_DIR}/Photopea_Linux_Compressed" ]]; then
    BIN_SRC="${ROOT_DIR}/Photopea_Linux_Compressed"
elif [[ -f "${ROOT_DIR}/Photopea_Linux" ]]; then
    BIN_SRC="${ROOT_DIR}/Photopea_Linux"
elif [[ -d "${ROOT_DIR}/src-go/assets" ]]; then
    echo "Building Linux binary from src-go..."
    (cd "${ROOT_DIR}/src-go" && GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o "${ROOT_DIR}/Photopea_Linux")
    BIN_SRC="${ROOT_DIR}/Photopea_Linux"
else
    echo "Error: No Linux binary found and src-go/assets/ is missing." >&2
    echo "Place Photopea static assets in src-go/assets/ and build first (see README.md)." >&2
    exit 1
fi

APPIMAGETOOL="${APPIMAGETOOL:-appimagetool}"
if ! command -v "${APPIMAGETOOL}" >/dev/null 2>&1; then
    echo "Error: appimagetool not found in PATH." >&2
    echo "Download it from https://github.com/AppImage/appimagetool/releases" >&2
    exit 1
fi

rm -rf "${APPDIR}"
mkdir -p "${APPDIR}/usr/bin"
mkdir -p "${APPDIR}/usr/share/applications"
mkdir -p "${APPDIR}/usr/share/icons/hicolor/512x512/apps"
mkdir -p "${DIST_DIR}"

install -m 0755 "${BIN_SRC}" "${APPDIR}/usr/bin/${PKG_NAME}"
install -m 0644 "${ROOT_DIR}/packaging/photopea-desktop.desktop" "${APPDIR}/${PKG_NAME}.desktop"
install -m 0644 "${ROOT_DIR}/packaging/photopea-desktop.desktop" "${APPDIR}/usr/share/applications/${PKG_NAME}.desktop"

if [[ -f "${ROOT_DIR}/src-go/assets/promo/icon512.png" ]]; then
    install -m 0644 "${ROOT_DIR}/src-go/assets/promo/icon512.png" "${APPDIR}/${PKG_NAME}.png"
    install -m 0644 "${ROOT_DIR}/src-go/assets/promo/icon512.png" "${APPDIR}/usr/share/icons/hicolor/512x512/apps/${PKG_NAME}.png"
else
    echo "Error: src-go/assets/promo/icon512.png is required by appimagetool." >&2
    exit 1
fi

cat > "${APPDIR}/AppRun" <<EOF
#!/usr/bin/env sh
HERE="\$(dirname "\$(readlink -f "\${0}")")"
exec "\${HERE}/usr/bin/${PKG_NAME}" "\$@"
EOF
chmod +x "${APPDIR}/AppRun"

OUT_FILE="${DIST_DIR}/Photopea_Desktop-${VERSION}-x86_64.AppImage"
ARCH=x86_64 "${APPIMAGETOOL}" "${APPDIR}" "${OUT_FILE}"
rm -rf "${APPDIR}"

echo "Built: ${OUT_FILE}"
