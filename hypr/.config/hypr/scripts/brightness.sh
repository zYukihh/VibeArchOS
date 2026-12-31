#!/usr/bin/env bash
# brightness.sh up|down|set <porcentaje>|status
#
# Ajusta el brillo por DDC/CI. Usa el monitor enfocado si admite DDC/CI; si no
# (por ejemplo HDMI-A-1, que no tiene control de brillo), usa el primer monitor
# que sí lo admita. Si no hay ningún monitor DDC/CI, recurre a brightnessctl
# (portátiles con backlight). El OSD lo dibuja el shell Quickshell.
set -euo pipefail

step="${BRIGHTNESS_STEP:-10}"
usage() {
    echo "Uso: $(basename "$0") up|down|set <porcentaje>|status" >&2
    exit 2
}

clamp() {
    local value="$1"
    ((value < 0)) && value=0
    ((value > 100)) && value=100
    printf '%s\n' "$value"
}

# Devuelve pares "<bus> <monitor>" de los monitores con DDC/CI válido.
ddc_map() {
    ddcutil detect --brief 2>/dev/null | awk '
        /^Invalid display/ { invalid = 1; bus = ""; next }
        /^Display [0-9]+/ { invalid = 0; bus = ""; next }
        /I2C bus:/ {
            line = $0
            sub(/.*\/dev\/i2c-/, "", line)
            bus = line
        }
        /DRM[_ ]?connector:/ {
            if (!invalid && bus != "") {
                line = $0
                sub(/.*card[0-9]+-/, "", line)
                gsub(/[[:space:]]/, "", line)
                if (line != "") {
                    print bus, line
                }
            }
            bus = ""
        }
    '
}

# Imprime "<bus> <monitor>" del monitor a controlar, priorizando el enfocado.
resolve_ddc() {
    local -A bus_of=()
    local bus name focused
    while read -r bus name; do
        [[ -n "$name" ]] && bus_of["$name"]="$bus"
    done < <(ddc_map)

    if ((${#bus_of[@]} == 0)); then
        return 1
    fi

    if command -v hyprctl >/dev/null 2>&1; then
        focused="$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused) | .name' 2>/dev/null | head -n1 || true)"
        if [[ -n "$focused" && -n "${bus_of[$focused]:-}" ]]; then
            printf '%s %s\n' "${bus_of[$focused]}" "$focused"
            return 0
        fi
        while read -r name; do
            if [[ -n "$name" && -n "${bus_of[$name]:-}" ]]; then
                printf '%s %s\n' "${bus_of[$name]}" "$name"
                return 0
            fi
        done < <(hyprctl monitors -j 2>/dev/null | jq -r '.[].name' 2>/dev/null || true)
    fi

    for name in "${!bus_of[@]}"; do
        printf '%s %s\n' "${bus_of[$name]}" "$name"
        return 0
    done
    return 1
}

# Devuelve "porcentaje maximo" leyendo el VCP 10 del bus indicado.
ddc_read() {
    local bus="$1" out
    out="$(ddcutil --bus "$bus" getvcp 10 2>/dev/null || true)"
    if [[ "$out" =~ current\ value\ =[[:space:]]*([0-9]+),[[:space:]]*max\ value\ =[[:space:]]*([0-9]+) ]]; then
        local current="${BASH_REMATCH[1]}" maximum="${BASH_REMATCH[2]}"
        ((maximum > 0)) || return 1
        printf '%s %s\n' "$(( (current * 100 + maximum / 2) / maximum ))" "$maximum"
        return 0
    fi
    return 1
}

# Aplica un porcentaje (0-100) en el bus DDC/CI indicado.
ddc_write() {
    local bus="$1" percent="$2" maximum="${3:-100}" raw
    raw=$(( (percent * maximum + 50) / 100 ))
    ((raw < 0)) && raw=0
    ddcutil --bus "$bus" setvcp 10 "$raw" --noverify >/dev/null 2>&1
}

show_osd() {
    local percent="$1" monitor="${2:-}"
    local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell"
    local label="$percent%"
    [[ -n "$monitor" ]] && label="$percent% ($monitor)"
    mkdir -p "$cache_dir" 2>/dev/null || true
    printf '%s\n' "$label" > "$cache_dir/brightness" 2>/dev/null || true
    local msg="$HOME/.local/bin/qs-msg"
    if [[ -x "$msg" ]]; then
        "$msg" osd-brightness "$percent" >/dev/null 2>&1 || true
    fi
}

# --- Fallback para portátiles con backlight en /sys/class/backlight ---
backlight_devices() {
    command -v brightnessctl >/dev/null 2>&1 || return 1
    brightnessctl -l -c backlight 2>/dev/null | awk -F"'" 'NF >= 4 { print $2 }'
}

backlight_fallback() {
    local action="$1" value="${2:-}" device devices=()
    mapfile -t devices < <(backlight_devices || true)
    ((${#devices[@]} > 0)) || return 1
    for device in "${devices[@]}"; do
        case "$action" in
            up) brightnessctl -q -d "$device" set "${step}%+" ;;
            down) brightnessctl -q -d "$device" set "${step}%-" ;;
            set) brightnessctl -q -d "$device" set "${value}%" ;;
            status) ;;
        esac
    done
    local percent
    percent="$(brightnessctl -m -d "${devices[0]}" 2>/dev/null | awk -F, '{ gsub(/%/, "", $4); print $4 }')"
    if [[ -n "$percent" ]]; then
        if [[ "$action" == "status" ]]; then
            echo "${percent}%"
        else
            show_osd "$percent"
        fi
    fi
    return 0
}

main() {
    local action="${1:-}"
    [[ -n "$action" ]] || usage

    if ! command -v ddcutil >/dev/null 2>&1; then
        backlight_fallback "$action" "${2:-}" || { echo "brightness: sin ddcutil ni backlight" >&2; exit 1; }
        return 0
    fi

    local target bus monitor
    if ! target="$(resolve_ddc)"; then
        # Sin monitores DDC/CI: intenta backlight (portátiles).
        backlight_fallback "$action" "${2:-}" || {
            echo "brightness: ningún monitor con DDC/CI ni backlight disponible" >&2
            exit 1
        }
        return 0
    fi
    read -r bus monitor <<<"$target"

    local current maximum
    if ! read -r current maximum < <(ddc_read "$bus"); then
        backlight_fallback "$action" "${2:-}" || {
            echo "brightness: no se pudo leer el brillo de $monitor (bus $bus)" >&2
            exit 1
        }
        return 0
    fi

    local new="$current"
    case "$action" in
        up) new="$(clamp $((current + step)))" ;;
        down) new="$(clamp $((current - step)))" ;;
        set)
            [[ "${2:-}" =~ ^[0-9]+$ ]] || usage
            new="$(clamp "$2")"
            ;;
        status)
            echo "$((current))% ($monitor)"
            return 0
            ;;
        *)
            usage
            ;;
    esac

    if ((new == current)) && [[ "$action" != "set" ]]; then
        show_osd "$current" "$monitor"
        return 0
    fi

    if ! ddc_write "$bus" "$new" "$maximum"; then
        echo "brightness: DDC/CI falló al escribir en $monitor (bus $bus)" >&2
        exit 1
    fi
    show_osd "$new" "$monitor"
}

main "$@"
