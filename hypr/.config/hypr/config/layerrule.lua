-- Capas del shell Quickshell propio (barra, paneles, toasts, OSD, polkit) y fondos.
local quickshell_layers = {
    "quickshell-bar",
    "quickshell-panel",
    "quickshell-toast",
    "quickshell-osd",
    "quickshell-polkit",
}

for _, namespace in ipairs(quickshell_layers) do
    hl.layer_rule({ match = { namespace = namespace }, blur = true })
    hl.layer_rule({ match = { namespace = namespace }, ignore_alpha = 0.1 })
end

hl.layer_rule({ match = { namespace = "mpvpaper" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "hyprpicker" }, animation = "fade" })
