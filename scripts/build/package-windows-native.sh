#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
VERSION="$(node -p 'require(process.argv[1]).version' "${ROOT}/package.json")"
NODE_VERSION="${NODE_VERSION:-22.13.0}"
NODE_ARCHIVE="node-v${NODE_VERSION}-win-x64.zip"
NODE_BASE_URL="https://nodejs.org/dist/v${NODE_VERSION}"
CACHE_DIR="${ROOT}/.cache/node"
STAGE_DIR="${ROOT}/build/windows-stage"
RELEASE_DIR="${ROOT}/release"
NODE_ZIP="${CACHE_DIR}/${NODE_ARCHIVE}"
SHASUMS="${CACHE_DIR}/SHASUMS256.txt"

if ! command -v makensis >/dev/null 2>&1; then
  echo 'NSIS (makensis) não está instalado.' >&2
  exit 1
fi

mkdir -p "${CACHE_DIR}" "${RELEASE_DIR}"
if [[ ! -f "${NODE_ZIP}" ]]; then
  curl --fail --location --retry 3 --output "${NODE_ZIP}" "${NODE_BASE_URL}/${NODE_ARCHIVE}"
fi
curl --fail --location --retry 3 --output "${SHASUMS}" "${NODE_BASE_URL}/SHASUMS256.txt"
EXPECTED="$(awk -v file="${NODE_ARCHIVE}" '$2 == file { print $1 }' "${SHASUMS}")"
if [[ -z "${EXPECTED}" ]]; then
  echo "Checksum não encontrado para ${NODE_ARCHIVE}" >&2
  exit 1
fi
ACTUAL="$(sha256sum "${NODE_ZIP}" | awk '{print $1}')"
if [[ "${EXPECTED}" != "${ACTUAL}" ]]; then
  echo "Checksum inválido para ${NODE_ARCHIVE}" >&2
  exit 1
fi

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/build" "${STAGE_DIR}/node-runtime" "${STAGE_DIR}/installer/windows" "${STAGE_DIR}/docs"

cd "${ROOT}"
pnpm install --frozen-lockfile
pnpm bundle:cli
cp "${ROOT}/build/agente-pessoal.js" "${STAGE_DIR}/build/"
unzip -q -j "${NODE_ZIP}" 'node-v*/node.exe' -d "${STAGE_DIR}/node-runtime"
cp "${ROOT}/installer/windows/agente-pessoal.cmd" "${STAGE_DIR}/installer/windows/"
cp "${ROOT}/README.md" "${ROOT}/.env.example" "${STAGE_DIR}/"
cp "${ROOT}/docs/INSTALL.md" "${ROOT}/docs/SECURITY.md" "${ROOT}/docs/STATUS.md" "${STAGE_DIR}/docs/"

OUT="${RELEASE_DIR}/agente_pessoal_setup_${VERSION}.exe"
rm -f "${OUT}"
makensis \
  -DAPP_VERSION="${VERSION}" \
  -DAPP_STAGE="${STAGE_DIR}" \
  -DAPP_OUT="${OUT}" \
  "${ROOT}/installer/windows/agente_pessoal.nsi"

if [[ ! -s "${OUT}" ]]; then
  echo "NSIS não gerou o arquivo esperado: ${OUT}" >&2
  exit 1
fi

(cd "${RELEASE_DIR}" && sha256sum "agente_pessoal_setup_${VERSION}.exe" > "agente_pessoal_setup_${VERSION}.exe.sha256")
printf 'Instalador Windows criado: %s\n' "${OUT}"
