#!/usr/bin/env bash
# Instala los dotfiles de Hyprland + shell propio Quickshell en $HOME usando GNU Stow.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${HOME}"

PACKAGES=(
    hypr
    quickshell
    kitty
    btop
    fuzzel
    qt6ct
    xdg
    swash
    artcraft
    wallpapers
)

if ! command -v stow >/dev/null 2>&1; then
    echo "Error: hace falta GNU Stow (stow)." >&2
    echo "  Arch/CachyOS: sudo pacman -S stow" >&2
    exit 1
fi

chmod +x \
    "$REPO_DIR/hypr/.config/hypr/scripts/brightness.sh" \
    "$REPO_DIR/hypr/.config/hypr/scripts/color-pick.sh" \
    "$REPO_DIR/hypr/.config/hypr/scripts/screenshot.sh" \
    "$REPO_DIR/hypr/.config/hypr/scripts/screenshot-all.sh" \
    "$REPO_DIR/hypr/.config/hypr/scripts/screenrecord.sh" \
    "$REPO_DIR/hypr/.config/hypr/scripts/volume.sh" \
    "$REPO_DIR/quickshell/.local/bin/qs-msg" \
    "$REPO_DIR/quickshell/.local/bin/qs-sysinfo" \
    "$REPO_DIR/quickshell/.local/bin/qs-clipboard-capture" \
    "$REPO_DIR/quickshell/.local/bin/emoji-picker" \
    "$REPO_DIR/fuzzel/.local/bin/app-launcher" \
    "$REPO_DIR/fuzzel/.local/bin/fuzzel-theme-sync" \
    "$REPO_DIR/wallpapers/.local/bin/wallpaper-apply" \
    "$REPO_DIR/wallpapers/.local/bin/wallpaper-select" \
    "$REPO_DIR/wallpapers/.local/bin/wallpaper-list" \
    "$REPO_DIR/wallpapers/.local/bin/wallpaper-set" \
    "$REPO_DIR/wallpapers/.local/bin/wallpaper-theme"

mkdir -p \
    "$TARGET/.config/wallpapers/custom" \
    "$TARGET/.config/kitty/themes" \
    "$TARGET/.config/btop/themes" \
    "$TARGET/.config/qt6ct/colors" \
    "$TARGET/.config/gtk-3.0" \
    "$TARGET/.config/gtk-4.0" \
    "$TARGET/.local/share/color-schemes" \
    "$TARGET/.cache/wallpaper-theme" \
    "$TARGET/.cache/quickshell" \
    "$TARGET/Pictures/Screenshots/fullscreen" \
    "$TARGET/Videos/ScreenRecords/fullscreen" \
    "$TARGET/Videos/ScreenRecords/area"

# Algunos archivos generados por wallpaper-theme (qt6ct.conf, btop.conf…) pueden
# haber reemplazado su enlace simbólico por una copia regular. Se apartan para
# que Stow pueda volver a enlazarlos sin abortar.
backup_dir="$TARGET/.cache/quickshell/backups/$(date +%Y%m%d-%H%M%S)"
for rel in ".config/qt6ct/qt6ct.conf" ".config/btop/btop.conf" ".config/fuzzel/colors.ini"; do
    tgt="$TARGET/$rel"
    if [[ -f "$tgt" && ! -L "$tgt" ]]; then
        real="$(realpath -m "$tgt" 2>/dev/null || printf '%s' "$tgt")"
        case "$real" in
            "$REPO_DIR"/*) continue ;;
        esac
        mkdir -p "$backup_dir"
        mv -f "$tgt" "$backup_dir/$(printf '%s' "$rel" | tr '/' '_')"
        echo "Conflicto de Stow: $rel apartado en $backup_dir"
    fi
done

echo "Enlazando paquetes con Stow en $TARGET…"
stow --dir="$REPO_DIR" --target="$TARGET" "${PACKAGES[@]}"

# Paleta de Fuzzel (no versionada): se genera si aún no existe.
if [[ -x "$TARGET/.local/bin/fuzzel-theme-sync" && ! -f "$TARGET/.config/fuzzel/colors.ini" ]]; then
    "$TARGET/.local/bin/fuzzel-theme-sync" >/dev/null 2>&1 || true
fi

# Config local de fondos (no versionada): si no existe, parte del ejemplo.
if [[ ! -f "$TARGET/.config/wallpapers/wallpapers.conf" ]]; then
    cp "$REPO_DIR/wallpapers/.config/wallpapers/wallpapers.conf.example" \
        "$TARGET/.config/wallpapers/wallpapers.conf"
    echo "Creado ~/.config/wallpapers/wallpapers.conf (edítalo con tus fondos)."
fi

[[ -f "$TARGET/.cache/quickshell/notes.json" ]] || printf '[]\n' > "$TARGET/.cache/quickshell/notes.json"

cat <<'EOF'

Hecho. Pasos siguientes:

  1. Cierra sesión y entra de nuevo en Hyprland (o ejecuta `hyprctl reload` y
     arranca el shell con `qs -n -d`).
  2. Añade tus vídeos/imágenes en ~/.config/wallpapers/custom, ajusta
     ~/.config/wallpapers/wallpapers.conf y aplica los fondos:
       ~/.local/bin/wallpaper-apply --all
     (genera la paleta del escritorio con `wallpaper-theme`).
  3. Instala el greeter grafico propio como greeter por defecto de greetd:
       sudo ./greeter/install.sh      (o: pkexec ./greeter/install.sh)
     y reinicia para entrar desde qs-greeter.
  4. Atajos y paneles: Super (Fuzzel), Super+R (centro de control),
     Super+W (selector de fondos), Super+Shift+M (monitor del sistema),
     Super+A (aplicaciones), Super+M (media), Super+Period (emojis),
     Super+Escape (bloqueo), etc.

Dependencias recomendadas (Arch/CachyOS):
  hyprland quickshell python-pillow kitty fuzzel mpvpaper ffmpeg
  ffmpegthumbnailer jq grim slurp swash gpu-screen-recorder wl-clipboard
  ddcutil polkit libnotify zenity playerctl network-manager-applet blueman
  btop qt6ct stow greetd imagemagick

  Fuzzel: si no está en los repos, coloca el binario en ~/.local/bin/fuzzel.
  Helium: helium-browser-bin (navegador por defecto, arranca en el workspace 2).
  Legcord: legcord (arranca en el workspace 6).

Limpieza opcional de restos de ArchEclipse (revisa antes las dependencias;
NO desinstales quickshell, que ahora es el shell del escritorio):
  sudo pacman -Rns coloreclipse-git walleclipse-git cwal-git \
       nwg-drawer nwg-displays rofi alacritty foot
  sudo rm -rf /etc/xdg/quickshell/archeclipse-greeter
  sudo rmdir /etc/xdg/quickshell 2>/dev/null || true
  ATENCION: si usas greetd, antes de borrar el greeter viejo comprueba
  /etc/greetd/config.toml; no debe apuntar a /etc/xdg/quickshell/
  archeclipse-greeter (usa qs-greeter o un greeter que exista).
  Si apunta a un archivo borrado, greetd falla y no aparece el login.

`noctalia`, `noctalia-greeter`, `fastfetch` y `cava` ya no son necesarios
cuando qs-greeter está instalado; puedes desinstalarlos cuando quieras.
EOF
