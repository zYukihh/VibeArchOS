#!/usr/bin/env bash
# screenshot.sh fullscreen|region|all [--edit] [--no-copy]
#
# Capturas con grim/slurp:
#   fullscreen  monitor enfocado (o --monitor NOMBRE)
#   region      área seleccionada con slurp
#   all         todos los monitores (delegado en screenshot-all.sh)
# Guarda en ~/Pictures/Screenshots/{fullscreen,area}/, copia al portapapeles,
# notifica y, con --edit, abre el editor de anotaciones swash.
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/i18n.sh"

mode="fullscreen"
edit=0
copy=1
monitor=""

while (($#)); do
    case "$1" in
        fullscreen|--now) mode="fullscreen"; shift ;;
        region|--area) mode="region"; shift ;;
        all|--all) mode="all"; shift ;;
        --edit|-e) edit=1; shift ;;
        --no-copy) copy=0; shift ;;
        --monitor)
            [[ $# -ge 2 ]] || { echo "screenshot.sh: --monitor requiere un nombre" >&2; exit 2; }
            monitor="$2"; shift 2 ;;
        *) echo "screenshot.sh: opción desconocida: $1" >&2; exit 2 ;;
    esac
done

command -v grim >/dev/null 2>&1 || { echo "screenshot.sh: falta grim" >&2; exit 127; }

if [[ "$mode" == "all" ]]; then
    exec "$(dirname -- "${BASH_SOURCE[0]}")/screenshot-all.sh" "$@"
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
base="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
stamp="$(date +%Y%m%d_%H%M%S)"

notify() {
    command -v notify-send >/dev/null 2>&1 || return 0
    notify-send -a "Screenshot" "$1" "$2" 2>/dev/null || true
}

if [[ "$mode" == "region" ]]; then
    command -v slurp >/dev/null 2>&1 || { echo "screenshot.sh: falta slurp" >&2; exit 127; }
    out_dir="$base/area"
    mkdir -p "$out_dir"
    file="$out_dir/screenshot_area_${stamp}.png"
    geom="$(slurp 2>/dev/null || true)"
    [[ -n "$geom" ]] || exit 0
    grim -g "$geom" "$file"
else
    out_dir="$base/fullscreen"
    mkdir -p "$out_dir"
    if [[ -z "$monitor" ]]; then
        monitor="$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.monitor // empty' 2>/dev/null || true)"
    fi
    [[ -n "$monitor" ]] || monitor="$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused) | .name' 2>/dev/null | head -n1 || true)"
    safe="${monitor//[^[:alnum:]_.-]/_}"
    [[ -n "$safe" ]] || safe="screen"
    file="$out_dir/screenshot_${safe}_${stamp}.png"
    if [[ -n "$monitor" ]]; then
        grim -o "$monitor" "$file"
    else
        grim "$file"
    fi
fi

[[ -s "$file" ]] || { echo "screenshot.sh: no se generó la captura" >&2; exit 1; }

if ((copy)) && command -v wl-copy >/dev/null 2>&1; then
    wl-copy --type image/png < "$file" 2>/dev/null || true
fi

if ((edit)) && command -v swash >/dev/null 2>&1; then
    (setsid -f swash "$file" >/dev/null 2>&1 &) || true
    notify "$(vibe_msg "Captura lista para editar" "Screenshot ready to edit")" "$(basename -- "$file")"
    printf '%s\n' "$file"
    exit 0
fi

notify "$(vibe_msg "Captura guardada" "Screenshot saved")" "$(basename -- "$file")"
printf '%s\n' "$file"
