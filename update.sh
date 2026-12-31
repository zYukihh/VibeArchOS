#!/usr/bin/env bash
# Actualiza VibeArchOS desde GitHub y reaplica la configuración.
set -euo pipefail

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
REPO_DIR="$(cd -- "$(dirname -- "$SELF")" && pwd)"

echo "Actualizando VibeArchOS en $REPO_DIR…"
git -C "$REPO_DIR" pull --ff-only
bash "$REPO_DIR/install.sh"

if ! diff -rq "$REPO_DIR/greeter/etc/xdg/quickshell/qs-greeter" /etc/xdg/quickshell/qs-greeter >/dev/null 2>&1; then
    echo "Actualizando el greeter del sistema…"
    sudo bash "$REPO_DIR/greeter/install.sh"
fi

echo "Hecho. Recarga el escritorio con: hyprctl reload && ~/.local/bin/qs-msg reload"
