#!/usr/bin/env bash
set -euo pipefail

VERSION="${VERSION:-0.1.0}"
APP_ID="com.github.jakubix30.PhotopeaDesktop"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
FP_DIR="${ROOT_DIR}/packaging/flatpak"
STAGE_DIR="${FP_DIR}/stage"
BUILD_DIR="${FP_DIR}/build-dir"
REPO_DIR="${FP_DIR}/repo"
DIST_DIR="${ROOT_DIR}/dist"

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

if [[ ! -f "${ROOT_DIR}/src-go/assets/promo/icon512.png" ]]; then
    echo "Error: src-go/assets/promo/icon512.png is required to stage Flatpak assets." >&2
    exit 1
fi

rm -rf "${STAGE_DIR}" "${BUILD_DIR}" "${REPO_DIR}"
mkdir -p "${STAGE_DIR}" "${DIST_DIR}"

install -m 0755 "${BIN_SRC}" "${STAGE_DIR}/photopea-desktop"
install -m 0644 "${ROOT_DIR}/packaging/photopea-desktop.desktop" "${STAGE_DIR}/photopea-desktop.desktop"
install -m 0644 "${ROOT_DIR}/src-go/assets/promo/icon512.png" "${STAGE_DIR}/icon512.png"

flatpak-builder --force-clean --repo="${REPO_DIR}" "${BUILD_DIR}" "${FP_DIR}/${APP_ID}.yml"

OUT_FILE="${DIST_DIR}/Photopea_Desktop-${VERSION}-x86_64.flatpak"
flatpak build-bundle "${REPO_DIR}" "${OUT_FILE}" "${APP_ID}"

rm -rf "${STAGE_DIR}" "${BUILD_DIR}" "${REPO_DIR}"
echo "Built: ${OUT_FILE}"
