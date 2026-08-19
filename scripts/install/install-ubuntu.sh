#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != Linux ]]; then
  echo 'Este instalador é destinado ao Ubuntu/Linux.' >&2
  exit 1
fi

exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/install-unix.sh"
