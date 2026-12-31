-- Lanzador Fuzzel: un toque de Super (al soltar) abre/cierra el lanzador.
local home = os.getenv("HOME") or ""
local launcher = home .. "/.local/bin/app-launcher"

hl.unbind("SUPER + SUPER_L")
hl.bind("SUPER + SUPER_L", hl.dsp.exec_cmd(launcher), { release = true })

-- Efecto glass: fade + blur de Hyprland sobre la capa de Fuzzel.
hl.layer_rule({ match = { namespace = "app-launcher" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "app-launcher" }, blur = true })
hl.layer_rule({ match = { namespace = "app-launcher" }, ignore_alpha = 0.1 })
