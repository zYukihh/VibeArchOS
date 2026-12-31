#!/usr/bin/env bash
# Instala el greeter propio (qs-greeter) en el sistema y lo deja como greeter
# por defecto de greetd. Ejecutar como root:  sudo ./greeter/install.sh
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO_DIR/greeter"

QML_DST="/etc/xdg/quickshell/qs-greeter"
CFG_DST="/etc/qs-greeter"
BIN_DST="/usr/local/bin"
DATA_DST="/var/lib/qs-greeter"

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    echo "Ejecuta este script como root (sudo ./greeter/install.sh)." >&2
    exit 1
fi

if ! id greeter >/dev/null 2>&1; then
    echo "Creando el usuario de sistema 'greeter' para greetd…"
    useradd --system --user-group --home-dir /var/lib/greeter --shell /usr/bin/nologin greeter
    install -d -m 700 -o greeter -g greeter /var/lib/greeter 2>/dev/null || true
fi

# Usuario real que ejecuta la instalación (para permisos de /var/lib/qs-greeter).
REAL_USER="${SUDO_USER:-}"
if [[ -z "$REAL_USER" && -n "${PKEXEC_UID:-}" ]]; then
    REAL_USER="$(getent passwd "$PKEXEC_UID" | cut -d: -f1)"
fi
if [[ -z "$REAL_USER" || "$REAL_USER" == "root" ]]; then
    REAL_USER="$(getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 { print $1; exit }')"
fi
if [[ -z "$REAL_USER" || "$REAL_USER" == "root" ]]; then
    echo "Error: no se pudo determinar el usuario del escritorio." >&2
    exit 1
fi
REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"

echo "Instalando qs-greeter (usuario del escritorio: $REAL_USER)…"

install -d -m 755 "$CFG_DST" "$QML_DST" "$BIN_DST"
install -m 644 "$SRC/etc/qs-greeter/hyprland.lua" "$CFG_DST/hyprland.lua"
for f in "$SRC"/etc/xdg/quickshell/qs-greeter/*; do
    install -m 644 "$f" "$QML_DST/$(basename "$f")"
done
install -m 755 "$SRC/usr/local/bin/qs-greeter-session" "$BIN_DST/qs-greeter-session"
install -m 755 "$SRC/usr/local/bin/qs-greeter-info" "$BIN_DST/qs-greeter-info"
chmod 755 "$QML_DST" "$CFG_DST"

# Datos del greeter (paleta y fondo sincronizados desde el escritorio).
install -d -m 2755 -o "$REAL_USER" -g greeter "$DATA_DST"

if [[ -f "$REAL_HOME/.cache/wallpaper-theme/theme.json" ]]; then
    install -m 644 -o "$REAL_USER" -g greeter \
        "$REAL_HOME/.cache/wallpaper-theme/theme.json" "$DATA_DST/theme.json"
fi

# Fondo inicial: extrae un fotograma 1920x1080 del fondo activo del usuario.
bg_source=""
while IFS= read -r line; do
    candidate="${line##* }"
    if [[ -f "$candidate" ]]; then
        bg_source="$candidate"
        break
    fi
done < <(ps -u "$REAL_USER" -o args= 2>/dev/null | awk '/mpvpaper/ { print }' || true)
if [[ -z "$bg_source" ]]; then
    bg_source="$(ls -t "$REAL_HOME"/.cache/wallpapers/frames/*.jpg 2>/dev/null | head -n 1 || true)"
fi
if [[ -n "$bg_source" && -f "$bg_source" ]]; then
    bg_tmp="$DATA_DST/background.tmp.$$.jpg"
    lower="${bg_source,,}"
    ext="${lower##*.}"
    case "$ext" in
        jpg|jpeg|png|webp|bmp|avif|gif)
            if command -v magick >/dev/null 2>&1; then
                magick "$bg_source" -resize '1920x1080^' -gravity center -extent 1920x1080 \
                    -quality 88 "$bg_tmp" 2>/dev/null || true
            fi
            ;;
        *)
            if command -v ffmpeg >/dev/null 2>&1; then
                ffmpeg -hide_banner -loglevel error -y -ss 2 -i "$bg_source" -frames:v 1 \
                    -vf 'scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080' \
                    -q:v 2 "$bg_tmp" 2>/dev/null \
                    || ffmpeg -hide_banner -loglevel error -y -ss 0 -i "$bg_source" -frames:v 1 \
                        -vf 'scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080' \
                        -q:v 2 "$bg_tmp" 2>/dev/null || true
            fi
            ;;
    esac
    if [[ -s "$bg_tmp" ]]; then
        chown "$REAL_USER":greeter "$bg_tmp" 2>/dev/null || true
        chmod 644 "$bg_tmp"
        mv -f "$bg_tmp" "$DATA_DST/background.jpg"
    else
        rm -f "$bg_tmp"
    fi
fi

# greetd: deja qs-greeter como greeter por defecto (con copia de seguridad).
if [[ -f /etc/greetd/config.toml ]]; then
    backup="/etc/greetd/config.toml.bak-$(date +%Y%m%d-%H%M%S)"
    cp -a /etc/greetd/config.toml "$backup"
    echo "Copia de /etc/greetd/config.toml en $backup"
fi
install -d -m 755 /etc/greetd
cat >/etc/greetd/config.toml <<'EOF'
[terminal]
vt = 1

[default_session]
command = "/usr/local/bin/qs-greeter-session"
user = "greeter"
EOF

systemctl reset-failed greetd 2>/dev/null || true
systemctl enable greetd.service >/dev/null 2>&1 || true

echo
echo "qs-greeter instalado y configurado como greeter por defecto de greetd."
echo "  - Interfaz:   $QML_DST"
echo "  - Compositor: $CFG_DST/hyprland.lua"
echo "  - Datos:      $DATA_DST (theme.json + background.jpg)"
echo "  - Log:        /tmp/qs-greeter.log"
echo
echo "Reinicia el equipo para entrar desde el nuevo greeter (o ejecuta"
echo "'systemctl start greetd' para probarlo ahora en la VT 1)."
