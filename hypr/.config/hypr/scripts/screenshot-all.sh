#!/usr/bin/env bash
# Captura todos los monitores con grim, guarda en ~/Pictures/Screenshots/fullscreen
# y copia los archivos al portapapeles (opcionalmente).
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/i18n.sh"

OUT_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots/fullscreen"
mkdir -p "$OUT_DIR"

command -v grim >/dev/null 2>&1 || { echo "screenshot-all: grim no está instalado" >&2; exit 127; }
command -v jq >/dev/null 2>&1 || { echo "screenshot-all: jq no está instalado" >&2; exit 127; }

mapfile -t monitors < <(hyprctl monitors -j | jq -r '.[] | select(.disabled != true) | .name')
if ((${#monitors[@]} == 0)); then
    echo "screenshot-all: no hay monitores" >&2
    exit 1
fi

stamp="$(date +%Y%m%d_%H%M%S)"
files=()
for monitor in "${monitors[@]}"; do
    safe="${monitor//[^[:alnum:]_.-]/_}"
    file="$OUT_DIR/screenshot_${safe}_${stamp}.png"
    if grim -o "$monitor" "$file"; then
        files+=("$file")
    else
        echo "screenshot-all: falló la captura de $monitor" >&2
    fi
done

if ((${#files[@]} == 0)); then
    echo "screenshot-all: no se capturó ninguna pantalla" >&2
    exit 1
fi

if command -v wl-copy >/dev/null 2>&1; then
    (for f in "${files[@]}"; do printf 'file://%s\n' "$f"; done) | wl-copy --type text/uri-list 2>/dev/null || true
fi

if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Screenshot" "$(vibe_msg "Capturas guardadas" "Screenshots saved")" "$(vibe_msg "${#files[@]} monitor(es)" "${#files[@]} display(s)") · ${files[0]}" 2>/dev/null || true
fi
printf '%s\n' "${files[@]}"
