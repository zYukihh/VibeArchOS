<div align="center">

<img src="screenshots/desktop.png" width="100%" alt="VibeArchOS — escritorio Hyprland + Quickshell"/>

# VibeArchOS

**Hyprland + shell propio en Quickshell. Identidad Nocturne, temas que siguen a tu wallpaper y greeter propio — todo en uno.**

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](#)
[![Hyprland](https://img.shields.io/badge/Hyprland-Lua-58E1FF?style=for-the-badge&logo=wayland&logoColor=black)](#)
[![Quickshell](https://img.shields.io/badge/Quickshell-0.3.2-E95420?style=for-the-badge&logo=qt&logoColor=white)](#)
[![Wayland](https://img.shields.io/badge/Wayland-nativo-FFBC00?style=for-the-badge&logo=wayland&logoColor=black)](#)
[![QML](https://img.shields.io/badge/QML-Qt_6-41CD52?style=for-the-badge&logo=qt&logoColor=white)](#)

</div>

---

## TL;DR

- **Qué es:** Arch/CachyOS + **Hyprland (Lua)** + **shell propio en Quickshell**: barra, 11 paneles, notificaciones, OSD, bloqueo, portapapeles, notas, selector de fondos, greeter propio y paleta dinámica por wallpaper. Sin Noctalia ni ArchEclipse.
- **Instalar:** un solo comando (abajo). Actualizar: `vibe-update`.
- **Probar primero:** `Super + W` (fondos) · `Super + R` (centro de control) · `Super + Z` (ajustes).
- **Atajos completos:** [`bind.lua`](hypr/.config/hypr/config/bind.lua) o panel **Ajustes** (`Super + Z`).

## Lo que tienes

| | |
| --- | --- |
| **Barra** | Flotante de 3 islas (38 px): lanzador, reloj, sistema en vivo, workspaces, ventana activa, media con ecualizador, bandeja, red, volumen, notificaciones y sesión. |
| **11 paneles** | Centro de control, monitor del sistema con gráficas, reproductor, calendario, portapapeles, notificaciones, sesión, ajustes, selector de ventanas, fondos y notas. |
| **Tematización** | Wallpaper → paleta completa con contraste automático (fondo, 5 superficies, 4 niveles de texto, acento con variantes, secundario, terciario y semánticos). Recarga en caliente del shell, Fuzzel, Kitty, btop, Qt, GTK, KDE y greeter. |
| **Greeter propio** | `qs-greeter` para greetd: tu fondo y paleta, reloj, cuenta, selector de sesión (Hyprland / Plasma), contraseña por PAM y teclado completo. |
| **Sistema** | Bloqueo de sesión, OSD, toasts, agente polkit propio, portapapeles con imágenes, notas, capturas, grabación, brillo DDC/CI. |
| **Lanzador** | Fuzzel con la misma paleta y geometría del shell. |
| **Idiomas** | Español / inglés automático según el locale del sistema en todo el shell, greeter, Fuzzel y notificaciones de los scripts. |

**Stack:** QML/QtQuick (Quickshell 0.3.2) · Hyprland (Lua) · Python 3 + Pillow · Bash · Kitty · Fuzzel · mpvpaper.

## Instalación

**Necesitas:** Arch Linux o derivada (CachyOS incluida) con Hyprland y Python 3. El resto se instala solo.

```bash
python3 <(curl -fsSL https://raw.githubusercontent.com/zYukihh/VibeArchOS/main/install.py)
```

El instalador clona el repo en `~/.local/share/VibeArchOS`, instala las dependencias oficiales con `pacman`, enlaza los dotfiles con GNU Stow, crea el comando `vibe-update` y configura `qs-greeter` como greeter de `greetd`. Solo pide `sudo` para los paquetes y el greeter.

```bash
vibe-update   # actualizar VibeArchOS cuando quieras
```

<details>
<summary><b>Instalación manual / desde el repo clonado</b></summary>

```bash
git clone https://github.com/zYukihh/VibeArchOS.git ~/VibeArchOS
cd ~/VibeArchOS
python3 install.py          # o: ./install.sh && sudo ./greeter/install.sh
```

Después, reinicia o recarga:

```bash
hyprctl reload
~/.local/bin/wallpaper-apply --all   # aplica fondos y genera la paleta
```

Si algún archivo de destino ya existe, Stow se negará a sobrescribirlo: muévelo o haz copia antes. Para actualizar el greeter tras cambiar archivos de `greeter/`: `sudo ./greeter/install.sh`.

**Apps opcionales (AUR):** `helium-browser-bin` y `legcord`; el instalador las intenta si tienes `yay` o `paru`.
</details>

## Esenciales

- **Fondos:** `Super + W` → selector visual con miniaturas. Añade los tuyos en `~/.config/wallpapers/custom` y ajusta `~/.config/wallpapers/wallpapers.conf`.
- **Tema:** `wallpaper-theme` (o **Ajustes → Regenerar tema**) recalcula toda la paleta al momento; no hace falta reiniciar nada.
- **Ajustes:** `Super + Z` → paleta, barra, No molestar, accesos de sistema y lista de atajos.
- **Documentación completa:** [`DOCUMENTACION.txt`](DOCUMENTACION.txt) (instalación, IPC, servicios, greeter, temas, solución de problemas).

## Atajos principales

| Atajo | Acción |
| --- | --- |
| `Super` (soltar) / `Super + A` | Abrir/cerrar Fuzzel |
| `Super + Return` / `Super + Ctrl + Return` | Kitty / Kitty flotante |
| `Super + P` / `Super + E` | btop en workspace 5 / Dolphin |
| `Super + R` / `Super + M` / `Super + Shift + M` | Centro de control / reproductor / monitor del sistema |
| `Super + W` / `Super + Z` / `Super + F1` | Selector de fondos / ajustes / ayuda (atajos) |
| `Super + V` / `Super + Shift + V` | Portapapeles |
| `Super + Period` / `Super + Shift + N` | Emojis / notas |
| `Super + Shift + Tab` / `Alt + Tab` | Selector de ventanas / siguiente ventana |
| `Super + Esc` / `Super + Shift + Esc` | Bloquear pantalla |
| `Super + Ctrl + Esc` / `Super + Ctrl + Shift + Esc` | Bloquear y suspender / apagar |
| `Super + Shift + S` / `Super + Ctrl + Shift + S` / `Super + Alt + S` | Captura del monitor / área / todos |
| `Print` / `Super + Print` | Captura de área / monitor |
| `Super + Shift + P` | Cuentagotas (copia el color) |
| `Super + Shift + R` / `Super + Ctrl + Shift + R` / `Super + Alt + R` | Grabar monitor / área / todos (alternar) |
| `Super + Q` / `Super + Shift + Q` | Cerrar / matar ventana |
| `Super + F` / `Super + D` | Pantalla completa / pseudo-maximizar |
| `Super + Space` / `Super + Alt + Space` | Flotar / fijar ventana |
| `Super + S` / `Super + Ctrl + S` | Workspace especial / mover ventana a especial |
| `Super + 1..0` · `Super + Ctrl + 1..0` · `Super + Shift + 1..0` | Ir / mover / mover sin seguir al workspace |
| `Super + KP_*` | Workspaces 11–20 (teclado numérico) |
| `Super + flechas` / `Ctrl + flechas` / `Shift + flechas` | Enfocar / mover / redimensionar ventana |
| `Super + clic izq.` / `Super + clic der.` / `Super + Shift + clic izq.` | Mover / redimensionar / Kitty flotante en rectángulo |
| `Super + B` / `Super + Alt + Backspace` | Recargar el shell / mostrar u ocultar la barra |
| `Alt + F11/F12` · `XF86Audio*` | Volumen, micrófono y multimedia (OSD propio) |
| `Alt + F2/F3` · `XF86MonBrightness*` | Brillo DDC/CI o backlight (OSD propio) |

> Lista completa y comentada en [`hypr/.config/hypr/config/bind.lua`](hypr/.config/hypr/config/bind.lua). El panel **Ajustes** también muestra los atajos.

## Visuales

| Escritorio | Fuzzel (`Super`) | Centro de control (`Super + R`) |
| --- | --- | --- |
| ![Escritorio](screenshots/desktop.png) | ![Fuzzel](screenshots/fuzzel.png) | ![Centro de control](screenshots/centro-control.png) |

| Monitor del sistema (`Super + Shift + M`) | Greeter propio | Fondos (`Super + W`) |
| --- | --- | --- |
| ![Monitor del sistema](screenshots/monitor-sistema.png) | ![Greeter](screenshots/greeter.png) | ![Fondos](screenshots/fondos.jpg) |

| Ajustes (`Super + Z`) | Calendario | Notificaciones |
| --- | --- | --- |
| ![Ajustes](screenshots/ajustes.jpg) | ![Calendario](screenshots/calendario.jpg) | ![Notificaciones](screenshots/notificaciones.jpg) |

| OSD (volumen · brillo · micrófono) | Toasts |
| --- | --- |
| ![OSD](screenshots/osd.jpg) | ![Toasts](screenshots/toasts.jpg) |

---

<details>
<summary><b>Cómo funciona — arquitectura, tematización, greeter y estructura (clic para expandir)</b></summary>

<br/>

**Una idea:** shell, scripts, greeter y temas se diseñan como un solo producto, no como piezas sueltas.

### Shell Quickshell

- `shell.qml` crea por monitor `Bar`, `PanelHost`, `ToastHost` y `OsdHost`, más `LockScreen`, `PolkitAgentWindow` e `Ipc`.
- **Servicios** (`services/`): `Theme`, `ShellState`, `Icons`, `Audio`, `Brightness`, `Media`, `Notifications`, `Clipboard`, `Notes`, `SystemInfo`, `Wallpapers`.
- **Componentes** (`components/`): `PanelCard`, `TextButton`, `IconButton`, `BarButton`, `ToggleSwitch`, `ShellSlider`; geometría 12/8/7/5 px, bordes *hairline* y estados hover/active/pressed coherentes.
- **Paneles** (`panels/`): `ControlCenter`, `SystemPanel`, `MediaPanel`, `CalendarPanel`, `ClipboardPanel`, `NotificationsPanel`, `SessionPanel`, `SettingsPanel`, `SwitcherPanel`, `WallpaperPanel`, `NotesPanel`.
- **IPC:** `qs-msg <comando>` o `qs ipc call shell <función>`; `qs-msg diag` resume el estado.

### Tematización dinámica

- `wallpaper-theme` analiza el fondo y escribe `~/.cache/wallpaper-theme/theme.json` con: `bgDeep`, `bg`, `surface`, `surfaceAlt`, `surfaceHigh`, `surfaceTop`, `fg`, `fgDim`, `muted`, `faint`, `accent`, `accentHover`, `accentPressed`, `accentSoft`, `accentFg`, `secondary`, `tertiary`, `success`, `warning`, `error`, `info` y `outline`.
- Los niveles de texto y acento se corrigen automáticamente para mantener contraste; las superficies desplazan ligeramente el tono dominante para crear profundidad.
- `Theme.qml` vigila `theme.json` y recarga toda la interfaz **en caliente**. En la misma pasada se regeneran Kitty, btop, Qt6CT, GTK 3/4, KDE, Fuzzel y la paleta del greeter (`/var/lib/qs-greeter`).

### Greeter propio (`qs-greeter`)

- `qs-greeter-session` arranca un Hyprland mínimo como usuario `greeter` y lanza `qs -p /etc/xdg/quickshell/qs-greeter`.
- Interfaz con el fondo y la paleta actuales del escritorio, reloj y fecha en español, cuenta, selector de sesión (Hyprland / Plasma Wayland; se omiten variantes `uwsm`) y contraseña por PAM usando `Quickshell.Services.Greetd`.
- En el monitor principal va la tarjeta y el teclado; en el resto, fondo y reloj. `Intro` envía, `↑`/`↓` cambia de sesión, `Esc` cancela.
- Instalación y configuración de greetd: `sudo ./greeter/install.sh` (copia de seguridad en `/etc/greetd/config.toml.bak-*`).

### Fondos y estructura

- `wallpaper-apply` lanza `mpvpaper` por monitor (vídeo o imagen), extrae el fotograma y llama a `wallpaper-theme`; también sincroniza `/var/lib/qs-greeter/background.jpg`.
- `wallpaper-list`, `wallpaper-set`, `wallpaper-select` y `wallpaper-theme` viven en `~/.local/bin`.
- Paquetes Stow: `hypr`, `quickshell`, `kitty`, `btop`, `fuzzel`, `qt6ct`, `xdg`, `swash`, `artcraft`, `wallpapers`; `greeter/` se instala aparte en el sistema.

```text
VibeArchOS/
├── hypr/          Hyprland en Lua + scripts (capturas, grabación, brillo, volumen, color)
├── quickshell/    Shell QML propio + utilidades .local/bin
├── greeter/       Greeter propio para greetd (QML + compositor + instalador)
├── wallpapers/    Fondos por monitor, selector y generador de paleta
├── fuzzel/ kitty/ btop/ qt6ct/ xdg/ swash/ artcraft/
├── screenshots/   Capturas del README
├── install.py     Instalador todo-en-uno
├── update.sh      Actualizador (vibe-update)
└── DOCUMENTACION.txt  Referencia completa
```

</details>

<details>
<summary><b>Requisitos y paquetes</b></summary>

<br/>

`install.py` instala automáticamente (Arch/CachyOS): `hyprland`, `quickshell`, `greetd`, `dbus`, `adwaita-fonts`, `ttf-jetbrains-mono-nerd`, `noto-fonts-emoji`, `kitty`, `fuzzel`, `btop`, `qt6ct`, `stow`, `mpvpaper`, `ffmpeg`, `ffmpegthumbnailer`, `imagemagick`, `jq`, `python-pillow`, `grim`, `slurp`, `swash`, `gpu-screen-recorder`, `wl-clipboard`, `wireplumber`, `playerctl`, `ddcutil`, `polkit`, `libnotify`, `zenity`, `network-manager-applet`, `nm-connection-editor`, `blueman`, `pavucontrol`, `git`, `curl`.

**No se versionan:** fondos personales (`~/.config/wallpapers/custom/`), `~/.config/wallpapers/wallpapers.conf`, cachés (`~/.cache/quickshell`, `~/.cache/wallpapers`, `~/.cache/wallpaper-theme`) ni temas generados (Kitty, btop, Qt6CT, GTK, KDE, `fuzzel/colors.ini`).

</details>

<details>
<summary><b>Problemas frecuentes</b></summary>

<br/>

- **Logs del shell:** `ls -t "$XDG_RUNTIME_DIR"/quickshell/by-id/*/log.qslog | head -1` y `strings <log> | grep -Ei "Error|TypeError|ReferenceError"`.
- **No aparece el greeter:** revisa `journalctl -b -u greetd`, `systemctl status greetd`, `/tmp/qs-greeter.log` y `/tmp/qs-greeter-runtime-961/quickshell/by-id/`. Restaura una copia de `/etc/greetd/config.toml.bak-*` si hace falta.
- **El greeter no usa tu fondo o paleta:** ejecuta `~/.local/bin/wallpaper-apply --all`.
- **Recargar el shell:** `~/.local/bin/qs-msg reload` (o `Super + B`); espera 2–3 s antes de otro comando IPC.
- **Sin fondos:** revisa `~/.config/wallpapers/wallpapers.conf` y ejecuta `~/.local/bin/wallpaper-apply --all`.
- **Teclado:** layout `es,us` con `grp:alt_shift_toggle`; cámbialo en `hypr/.config/hypr/config/input.lua`.

</details>

---

## Créditos

- Atajos y base de Hyprland heredados de **[ArchEclipse](https://github.com/AymanLyesri/ArchEclipse)** de AymanLyesri.
- Shell Quickshell, greeter `qs-greeter`, identidad visual **Nocturne**, sistema de temas y scripts: propios de VibeArchOS.
- Capturas tomadas en `DP-1` (1920×1080) y `HDMI-A-1` (1080×1920). Los fondos de las capturas son personales y no se incluyen en el repo.
