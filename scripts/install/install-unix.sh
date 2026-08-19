#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DEFAULT_INSTALL_DIR="${HOME}/.local/share/agente_pessoal"
DEFAULT_BIN_DIR="${HOME}/.local/bin"

printf '\n%s\n' 'agente_pessoal — instalação local'
printf '%s\n\n' 'Este instalador não solicita nem armazena tokens bancários, do WhatsApp, Telegram ou Google.'

if [[ "${OSTYPE:-}" != darwin* && "$(uname -s)" != Linux ]]; then
  echo "Sistema não suportado por este instalador: $(uname -s)" >&2
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo 'Node.js 22 ou superior é obrigatório. Instale-o e execute novamente.' >&2
  exit 1
fi

NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
if (( NODE_MAJOR < 22 )); then
  echo "Node.js 22 ou superior é obrigatório. Encontrado: $(node --version)" >&2
  exit 1
fi

if ! command -v pnpm >/dev/null 2>&1; then
  echo 'pnpm 11 é obrigatório. Instale-o com corepack ou npm e execute novamente.' >&2
  exit 1
fi

read -r -p "Diretório de instalação [${DEFAULT_INSTALL_DIR}]: " INSTALL_DIR
INSTALL_DIR="${INSTALL_DIR:-$DEFAULT_INSTALL_DIR}"
read -r -p 'Inicializar o perfil local agora? [S/n]: ' INITIALIZE
INITIALIZE="${INITIALIZE:-S}"

mkdir -p "${INSTALL_DIR}" "${DEFAULT_BIN_DIR}"
cp -R "${PROJECT_ROOT}/packages" "${INSTALL_DIR}/"
cp -R "${PROJECT_ROOT}/scripts" "${INSTALL_DIR}/"
cp "${PROJECT_ROOT}/package.json" "${PROJECT_ROOT}/pnpm-lock.yaml" "${PROJECT_ROOT}/pnpm-workspace.yaml" "${PROJECT_ROOT}/tsconfig.json" "${PROJECT_ROOT}/tsconfig.base.json" "${PROJECT_ROOT}/.env.example" "${PROJECT_ROOT}/README.md" "${INSTALL_DIR}/"
find "${INSTALL_DIR}" -type d -name node_modules -prune -exec rm -rf {} +
find "${INSTALL_DIR}" -type f -name '*.tsbuildinfo' -delete

cd "${INSTALL_DIR}"
pnpm install --prod=false
pnpm build

cat > "${DEFAULT_BIN_DIR}/agente-pessoal" <<EOF
#!/usr/bin/env bash
exec node "${INSTALL_DIR}/packages/core/dist/cli.js" "\$@"
EOF
chmod 0755 "${DEFAULT_BIN_DIR}/agente-pessoal"

if [[ "$INITIALIZE" =~ ^[SsYy]$ ]]; then
  "${DEFAULT_BIN_DIR}/agente-pessoal" init
fi

printf '\nInstalação concluída.\n'
printf 'Comando: %s\n' "${DEFAULT_BIN_DIR}/agente-pessoal"
printf 'Se o comando não for encontrado, adicione %s ao PATH.\n' "${DEFAULT_BIN_DIR}"
