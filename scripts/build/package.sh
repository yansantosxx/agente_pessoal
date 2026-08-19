#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
VERSION="$(node -p 'require(process.argv[1]).version' "${ROOT}/package.json")"
TARGET="${1:-$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)}"
RELEASE_DIR="${ROOT}/release"
STAGE_DIR="${RELEASE_DIR}/stage/agente_pessoal-${VERSION}-${TARGET}"

rm -rf "${RELEASE_DIR}"
mkdir -p "${STAGE_DIR}"

cd "${ROOT}"
pnpm install --frozen-lockfile
pnpm build

mkdir -p "${STAGE_DIR}/packages" "${STAGE_DIR}/scripts/install" "${STAGE_DIR}/docs"
cp package.json pnpm-lock.yaml pnpm-workspace.yaml .env.example README.md "${STAGE_DIR}/"
cp -R packages/* "${STAGE_DIR}/packages/"
cp scripts/install/install-*.sh "${STAGE_DIR}/scripts/install/"
cp docs/* "${STAGE_DIR}/docs/"
find "${STAGE_DIR}" -type d -name node_modules -prune -exec rm -rf {} +
find "${STAGE_DIR}" -type f -name '*.tsbuildinfo' -delete
chmod +x "${STAGE_DIR}/scripts/install/"*.sh

ARCHIVE_BASE="${RELEASE_DIR}/agente_pessoal-${VERSION}-${TARGET}"
tar -C "${RELEASE_DIR}/stage" -czf "${ARCHIVE_BASE}.tar.gz" "agente_pessoal-${VERSION}-${TARGET}"
if command -v zip >/dev/null 2>&1; then
  (cd "${RELEASE_DIR}/stage" && zip -qr "${ARCHIVE_BASE}.zip" "agente_pessoal-${VERSION}-${TARGET}")
fi

(cd "${RELEASE_DIR}" && sha256sum agente_pessoal-${VERSION}-${TARGET}.* > SHA256SUMS)
rm -rf "${RELEASE_DIR}/stage"
printf 'Artefatos criados em %s\n' "${RELEASE_DIR}"
