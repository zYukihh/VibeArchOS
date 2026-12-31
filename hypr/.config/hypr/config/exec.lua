local home = os.getenv("HOME") or ""
local scriptsDir = home .. "/.config/hypr/scripts"

hl.on("hyprland.start", function()
    -- Exporta el entorno Wayland a systemd y a los servicios de activación D-Bus.
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    -- Shell propio en Quickshell: barra, paneles, notificaciones, OSD, bloqueo
    -- de sesión, portapapeles, notas y agente polkit.
    hl.exec_cmd("qs -n -d")
    -- Historial del portapapeles (wl-paste --watch), desacoplado del shell.
    hl.exec_cmd("setsid -f " .. home .. "/.local/bin/qs-clipboard-capture")

    -- Bandejas de red y Bluetooth.
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")

    -- Fondos por monitor (mpvpaper/imagen) y paleta del escritorio.
    hl.exec_cmd(home .. "/.local/bin/wallpaper-apply --all")

    -- Apps de inicio en sus workspaces (los workspace rules están en windowrule.lua).
    hl.exec_cmd("kitty zsh -ic btop", { workspace = "5 silent" })
    hl.exec_cmd("helium-browser")
    hl.exec_cmd("legcord")
end)

-- Al conectar un monitor nuevo, aplica su fondo y actualiza la paleta.
hl.on("monitor.added", function(monitor)
    local name = type(monitor) == "table" and (monitor.name or monitor.output) or nil
    if not name then
        return
    end
    name = tostring(name):gsub("[^%w%._:%-]", "")
    hl.exec_cmd("sleep 1 && " .. home .. "/.local/bin/wallpaper-apply --monitor " .. name)
end)
