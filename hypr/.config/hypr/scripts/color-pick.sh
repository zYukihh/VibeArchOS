#!/usr/bin/env bash
# color-pick.sh: selector de color con hyprpicker; copia el HEX al portapapeles
# y lo notifica. Con --format rgb|hsl|hsv|cmyk cambia el formato de salida.
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/i18n.sh"

format="${COLOR_PICK_FORMAT:-hex}"
while (($#)); do
    case "$1" in
        -f|--format) format="${2:-hex}"; shift 2 ;;
        *) break ;;
    esac
done

if ! command -v hyprpicker >/dev/null 2>&1; then
    notify-send -a "Color" "$(vibe_msg "Selector de color" "Color picker")" "$(vibe_msg "hyprpicker no está instalado" "hyprpicker is not installed")" 2>/dev/null || true
    exit 127
fi

color="$(hyprpicker -f "$format" 2>/dev/null || true)"
[[ -n "$color" ]] || exit 0

if command -v wl-copy >/dev/null 2>&1; then
    printf '%s' "$color" | wl-copy 2>/dev/null || true
fi

if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Color" "$(vibe_msg "Color copiado: $color" "Color copied: $color")" "$(vibe_msg "Pegado en el portapapeles" "Copied to clipboard")" 2>/dev/null || true
fi

printf '%s\n' "$color"
