#!/usr/bin/env bash
set -euo pipefail

VERSION="${VERSION:-0.1.0}"
ARCH="amd64"
PKG_NAME="photopea-desktop"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DIST_DIR="${ROOT_DIR}/dist"
STAGE_DIR="${ROOT_DIR}/packaging/deb/build/${PKG_NAME}_${VERSION}_${ARCH}"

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

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/DEBIAN"
mkdir -p "${STAGE_DIR}/usr/bin"
mkdir -p "${STAGE_DIR}/usr/share/applications"
mkdir -p "${STAGE_DIR}/usr/share/icons/hicolor/512x512/apps"
mkdir -p "${DIST_DIR}"

install -m 0755 "${BIN_SRC}" "${STAGE_DIR}/usr/bin/${PKG_NAME}"
install -m 0644 "${ROOT_DIR}/packaging/photopea-desktop.desktop" "${STAGE_DIR}/usr/share/applications/${PKG_NAME}.desktop"

if [[ -f "${ROOT_DIR}/src-go/assets/promo/icon512.png" ]]; then
    install -m 0644 "${ROOT_DIR}/src-go/assets/promo/icon512.png" "${STAGE_DIR}/usr/share/icons/hicolor/512x512/apps/${PKG_NAME}.png"
else
    echo "Warning: src-go/assets/promo/icon512.png not found; package will be built without an icon."
fi

INSTALLED_SIZE="$(du -sk "${STAGE_DIR}/usr" | awk '{print $1}')"

cat > "${STAGE_DIR}/DEBIAN/control" <<EOF
Package: ${PKG_NAME}
Version: ${VERSION}
Section: graphics
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Maintainer: jakubix30 <https://github.com/jakubix30/photopea-desktop>
Recommends: chromium | chromium-browser | google-chrome-stable | brave-browser | microsoft-edge-stable
Description: Lightweight desktop launcher for a local copy of Photopea
 Serves embedded Photopea static assets from memory on a random localhost port
 and opens the editor in an isolated Chromium app window.
EOF

OUT_FILE="${DIST_DIR}/${PKG_NAME}_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "${STAGE_DIR}" "${OUT_FILE}"
rm -rf "${ROOT_DIR}/packaging/deb/build"

echo "Built: ${OUT_FILE}"
