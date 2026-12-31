#!/usr/bin/env bash
# volume.sh up|down|mute|mic-mute|mic-up|mic-down|status
#
# Controla el volumen con wpctl (PipeWire) y muestra el OSD del shell
# Quickshell (~/.local/bin/qs-msg). Paso configurable con VOLUME_STEP (5 %).
set -euo pipefail

step="${VOLUME_STEP:-5}"
action="${1:-}"

usage() {
    echo "Uso: $(basename "$0") up|down|mute|mic-mute|mic-up|mic-down|status" >&2
    exit 2
}

command -v wpctl >/dev/null 2>&1 || { echo "volume.sh: falta wpctl (wireplumber)" >&2; exit 127; }

osd() {
    local kind="$1" percent="$2" muted="$3"
    local msg="$HOME/.local/bin/qs-msg"
    if [[ -x "$msg" ]]; then
        "$msg" "$kind" "$percent" "$muted" >/dev/null 2>&1 || true
    fi
}

# Imprime "porcentaje muted" del sink/source por defecto.
read_state() {
    local target="$1" raw vol muted=0
    raw="$(wpctl get-volume "$target" 2>/dev/null || true)"
    vol="$(awk '{print $2}' <<<"$raw")"
    [[ -n "$vol" ]] || vol=0
    [[ "$raw" == *MUTED* ]] && muted=1
    local percent
    percent="$(awk -v v="$vol" 'BEGIN { printf "%d", (v * 100) + 0.5 }')"
    ((percent < 0)) && percent=0
    ((percent > 100)) && percent=100
    printf '%s %s\n' "$percent" "$muted"
}

change_sink() {
    local dir="$1"
    if ((dir > 0)); then
        wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 >/dev/null 2>&1 || true
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ "${step}%+" >/dev/null 2>&1 || true
    else
        wpctl set-volume @DEFAULT_AUDIO_SINK@ "${step}%-" >/dev/null 2>&1 || true
    fi
    read -r percent muted < <(read_state @DEFAULT_AUDIO_SINK@)
    osd osd-volume "$percent" "$([[ "$muted" == 1 ]] && echo true || echo false)"
}

change_source() {
    local dir="$1"
    if ((dir > 0)); then
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0 >/dev/null 2>&1 || true
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ "${step}%+" >/dev/null 2>&1 || true
    else
        wpctl set-volume @DEFAULT_AUDIO_SOURCE@ "${step}%-" >/dev/null 2>&1 || true
    fi
    read -r percent muted < <(read_state @DEFAULT_AUDIO_SOURCE@)
    osd osd-mic "$percent" "$([[ "$muted" == 1 ]] && echo true || echo false)"
}

main() {
    case "$action" in
        up)
            change_sink 1
            ;;
        down)
            change_sink -1
            ;;
        mute)
            wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle >/dev/null 2>&1 || true
            read -r percent muted < <(read_state @DEFAULT_AUDIO_SINK@)
            osd osd-volume "$percent" "$([[ "$muted" == 1 ]] && echo true || echo false)"
            ;;
        mic-mute)
            wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle >/dev/null 2>&1 || true
            read -r percent muted < <(read_state @DEFAULT_AUDIO_SOURCE@)
            osd osd-mic "$percent" "$([[ "$muted" == 1 ]] && echo true || echo false)"
            ;;
        mic-up)
            change_source 1
            ;;
        mic-down)
            change_source -1
            ;;
        status)
            read -r percent muted < <(read_state @DEFAULT_AUDIO_SINK@)
            echo "Salida: ${percent}%$([[ "$muted" == 1 ]] && echo ' (silenciada)')"
            read -r percent muted < <(read_state @DEFAULT_AUDIO_SOURCE@)
            echo "Micrófono: ${percent}%$([[ "$muted" == 1 ]] && echo ' (silenciado)')"
            ;;
        *)
            usage
            ;;
    esac
}

main "$@"
