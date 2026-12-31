#!/usr/bin/env bash
# Grabación de pantalla con gpu-screen-recorder (monitor, área o todos los monitores).
# Uso: screenrecord.sh start [--area] [--monitor NAME] [--all]
#      screenrecord.sh stop | toggle [--area] [--monitor NAME] [--all]
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/i18n.sh"

# Ajustes de grabación
VIDEO_CODEC="${SCREENRECORD_CODEC:-auto}"
VIDEO_QUALITY="${SCREENRECORD_QUALITY:-very_high}"
COLOR_RANGE="${SCREENRECORD_COLOR_RANGE:-limited}"
AUDIO_CODEC="${SCREENRECORD_AUDIO_CODEC:-opus}"
FRAME_RATE="${SCREENRECORD_FPS:-60}"
RECORD_CURSOR="${SCREENRECORD_CURSOR:-true}"
OUTPUT_DEVICE="${SCREENRECORD_OUTPUT:-default_output}"
INPUT_DEVICE="${SCREENRECORD_INPUT:-none}"
CONTAINER="${SCREENRECORD_CONTAINER:-mp4}"
RECORD_DIR="${SCREENRECORD_DIR:-$HOME/Videos/ScreenRecords}"

pid_file="/tmp/screenrecord.pid"
file_name="/tmp/screenrecord_name"
monitor_file="/tmp/screenrecord_monitor"
log_file="/tmp/screenrecord.log"
recorder_log_file="/tmp/screenrecord-gpu.log"

slog() {
    echo "$(date +%Y%m%d_%H%M%S) [$$] $*" >> "$log_file" 2>/dev/null || true
}

notify() {
    notify-send -a "Recorder" -i "media-record" "$1" "$2" 2>/dev/null || true
}

is_recorder_pid() {
    [[ "${1:-}" =~ ^[0-9]+$ ]] || return 1
    [[ -r "/proc/$1/cmdline" ]] || return 1
    local executable=""
    IFS= read -r -d '' executable < "/proc/$1/cmdline" || true
    [[ "${executable##*/}" == "gpu-screen-recorder" ]]
}

recorder_pids() {
    pgrep -f '(^|/)gpu-screen-recorder([[:space:]]|$)' 2>/dev/null || true
}

drop_stale_pid() {
    if [[ -f "$pid_file" ]]; then
        local alive=0 p
        while IFS= read -r p; do
            if is_recorder_pid "$p"; then
                alive=1
                break
            fi
        done < "$pid_file"
        if [[ $alive -eq 0 ]]; then
            rm -f "$pid_file" "$file_name" "$monitor_file"
        fi
    fi
}

start() {
    local area=0 monitor="" all=0
    while (($#)); do
        case "$1" in
            --area) area=1; shift ;;
            --monitor)
                [[ $# -ge 2 ]] || { echo "--monitor requiere un nombre" >&2; exit 2; }
                monitor="$2"; shift 2 ;;
            --all) all=1; shift ;;
            *) echo "Opción desconocida para start: $1" >&2; exit 2 ;;
        esac
    done

    if [[ "$area" -eq 1 && "$all" -eq 1 ]]; then
        echo "--area y --all no se pueden combinar" >&2
        exit 2
    fi
    if [[ "$all" -eq 0 && -z "$monitor" ]]; then
        monitor="$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.monitor // empty' 2>/dev/null || true)"
    fi
    if [[ "$all" -eq 0 && -z "$monitor" ]]; then
        echo "No se pudo determinar el monitor enfocado" >&2
        exit 1
    fi

    local full_dir="$RECORD_DIR/fullscreen" area_dir="$RECORD_DIR/area"
    mkdir -p "$full_dir" "$area_dir"
    drop_stale_pid
    if [[ -f "$pid_file" ]]; then
        echo "Ya se está grabando (pid $(tr '\n' ' ' < "$pid_file"))" >&2
        exit 1
    fi
    : > "$recorder_log_file" 2>/dev/null || true
    if ! command -v gpu-screen-recorder >/dev/null 2>&1; then
        echo "gpu-screen-recorder no está instalado" >&2
        exit 127
    fi

    local timestamp
    timestamp="$(date +%Y%m%d_%H%M%S)"

    local geometry=""
    if [[ "$area" -eq 1 ]]; then
        exec {area_lock}>/tmp/screenrecord-area.lock
        if ! flock -n "$area_lock"; then
            exec {area_lock}>&-
            exit 0
        fi
        if pgrep -x slurp >/dev/null 2>&1; then
            exec {area_lock}>&-
            exit 0
        fi

        command -v slurp >/dev/null 2>&1 || { echo "slurp no está instalado" >&2; exec {area_lock}>&-; exit 127; }

        local freeze_pid="" selection=""
        if command -v hyprpicker >/dev/null 2>&1; then
            hyprpicker -rz >/dev/null 2>&1 & freeze_pid=$!
            sleep 0.2
        fi
        if selection="$(slurp -f '%wx%h+%x+%y' </dev/null 2>>"$log_file")"; then
            geometry="$selection"
        else
            [[ -z "$freeze_pid" ]] || { kill "$freeze_pid" 2>/dev/null || true; wait "$freeze_pid" 2>/dev/null || true; }
            exec {area_lock}>&-
            exit 1
        fi
        [[ -z "$freeze_pid" ]] || { kill "$freeze_pid" 2>/dev/null || true; wait "$freeze_pid" 2>/dev/null || true; }
        exec {area_lock}>&-
    fi

    local -a recorder_options audio_options monitors pids files monitor_names
    recorder_options=(-c "$CONTAINER" -k "$VIDEO_CODEC" -q "$VIDEO_QUALITY" -cr "$COLOR_RANGE" \
        -ac "$AUDIO_CODEC" -f "$FRAME_RATE" \
        -cursor "$([[ "$RECORD_CURSOR" == "true" ]] && echo yes || echo no)" -v no)
    audio_options=()
    local audio_source=""
    if [[ "$OUTPUT_DEVICE" != "none" && -n "$OUTPUT_DEVICE" ]]; then
        audio_source="$OUTPUT_DEVICE"
    fi
    if [[ "$INPUT_DEVICE" != "none" && -n "$INPUT_DEVICE" ]]; then
        audio_source="${audio_source:+$audio_source|}$INPUT_DEVICE"
    fi
    [[ -z "$audio_source" ]] || audio_options+=(-a "$audio_source")

    pids=()
    files=()
    monitor_names=()

    launch_one() {
        local capture="$1" target_monitor="$2" output_file="$3"
        local -a capture_options=() command
        [[ -z "${4:-}" ]] || capture_options=(-region "$4")
        command=(gpu-screen-recorder -w "$capture" "${capture_options[@]}" "${recorder_options[@]}" "${audio_options[@]}" -o "$output_file")
        local command_log
        printf -v command_log '%q ' "${command[@]}"
        slog "start cmd: ${command_log}"
        "${command[@]}" </dev/null >>"$recorder_log_file" 2>&1 &
        local rec_pid
        rec_pid=$!
        pids+=("$rec_pid")
        files+=("$output_file")
        monitor_names+=("$target_monitor")
    }

    if [[ "$area" -eq 1 ]]; then
        launch_one region "$monitor" "$area_dir/screenrecord_area_${timestamp}.${CONTAINER}" "$geometry"
    elif [[ "$all" -eq 1 ]]; then
        mapfile -t monitors < <(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.disabled != true) | .name' 2>/dev/null || true)
        if ((${#monitors[@]} == 0)); then
            echo "No se encontraron monitores" >&2
            exit 1
        fi
        for monitor in "${monitors[@]}"; do
            [[ -n "$monitor" ]] || continue
            local safe_monitor
            safe_monitor="$(printf '%s' "$monitor" | sed 's/[^[:alnum:]_.-]/_/g')"
            launch_one "$monitor" "$monitor" "$full_dir/screenrecord_${safe_monitor}_${timestamp}.${CONTAINER}"
            sleep 0.15
        done
    else
        launch_one "$monitor" "$monitor" "$full_dir/screenrecord_${timestamp}.${CONTAINER}"
    fi

    if ((${#pids[@]} == 0)); then
        echo "No se inició ningún proceso de grabación" >&2
        exit 1
    fi
    printf '%s\n' "${pids[@]}" > "$pid_file"
    printf '%s\n' "${files[@]}" > "$file_name"
    printf '%s\n' "${monitor_names[@]}" > "$monitor_file"

    sleep 1
    local failed=0 idx pid
    for idx in "${!pids[@]}"; do
        pid="${pids[$idx]}"
        if ! is_recorder_pid "$pid"; then
            slog "start FAILED: pid=$pid file=${files[$idx]}"
            wait "$pid" 2>/dev/null || true
            failed=1
        fi
    done
    if [[ "$failed" -eq 1 ]]; then
        for pid in "${pids[@]}"; do
            is_recorder_pid "$pid" && kill -INT "$pid" 2>/dev/null || true
        done
        sleep 0.5
        for pid in "${pids[@]}"; do
            is_recorder_pid "$pid" && kill -KILL "$pid" 2>/dev/null || true
        done
        rm -f -- "$pid_file" "$file_name" "$monitor_file" "${files[@]}"
        echo "gpu-screen-recorder no pudo iniciar; mira $log_file y $recorder_log_file" >&2
        [[ ! -s "$recorder_log_file" ]] || tail -n 20 "$recorder_log_file" >&2
        exit 1
    fi

    if ((${#files[@]} == 1)); then
        notify "$(vibe_msg "Grabación iniciada" "Recording started")" "$(basename "${files[0]}")"
    else
        notify "$(vibe_msg "Grabación iniciada" "Recording started")" "$(vibe_msg "${#files[@]} monitores" "${#files[@]} displays")"
    fi
}

stop() {
    drop_stale_pid
    local -a targets files
    targets=()
    files=()

    if [[ -f "$pid_file" ]]; then
        while IFS= read -r target; do
            is_recorder_pid "$target" && targets+=("$target")
        done < "$pid_file"
    else
        mapfile -t targets < <(recorder_pids)
        if ((${#targets[@]} == 0)); then
            echo "No hay grabación activa" >&2
            exit 1
        fi
    fi

    for target in "${targets[@]}"; do kill -INT "$target" 2>/dev/null || true; done
    for _ in $(seq 1 50); do
        local active=0
        for target in "${targets[@]}"; do
            if is_recorder_pid "$target"; then active=1; break; fi
        done
        [[ "$active" -eq 1 ]] || break
        sleep 0.1
    done
    for target in "${targets[@]}"; do
        is_recorder_pid "$target" && kill -KILL "$target" 2>/dev/null || true
    done
    sleep 0.2

    if [[ -f "$file_name" ]]; then
        while IFS= read -r file; do
            [[ -n "$file" ]] && files+=("$file")
        done < "$file_name"
    fi
    rm -f "$pid_file" "$file_name" "$monitor_file"

    if ((${#files[@]} > 0)); then
        if command -v wl-copy >/dev/null 2>&1; then
            (for file in "${files[@]}"; do printf 'file://%s\n' "$file"; done) | wl-copy --type text/uri-list 2>/dev/null || true
        fi
        notify "$(vibe_msg "Grabación detenida" "Recording stopped")" "$(vibe_msg "Guardados ${#files[@]} archivo(s)" "Saved ${#files[@]} file(s)")"
    else
        notify "$(vibe_msg "Grabación detenida" "Recording stopped")" "$(vibe_msg "Grabación finalizada" "Recording finished")"
    fi
}

case "${1:-}" in
    start) shift; start "$@" ;;
    toggle)
        shift
        drop_stale_pid
        if [[ -f "$pid_file" ]]; then stop; else start "$@"; fi ;;
    stop) stop ;;
    *) echo "Uso: $0 start [--area] [--monitor NAME] [--all] | stop | toggle [--area] [--monitor NAME] [--all]" >&2; exit 1 ;;
esac
