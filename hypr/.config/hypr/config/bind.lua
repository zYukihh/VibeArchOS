-- Atajos de ArchEclipse (mismas teclas) adaptados al shell Quickshell propio.
local home = os.getenv("HOME") or ""
local scriptsDir = home .. "/.config/hypr/scripts"
local screenshot = scriptsDir .. "/screenshot.sh"
local screenrecord = scriptsDir .. "/screenrecord.sh"
local brightness = scriptsDir .. "/brightness.sh"
local terminal = "kitty"
local scripts = require("config.scripts")

-- Quickshell: bloqueo de sesión y cadena de suspensión (el bloqueo tarda un
-- poco en engancharse; dormimos 1 s antes de suspender).
local qsMsg = home .. "/.local/bin/qs-msg"
local lock = qsMsg .. " lock"
local suspend = qsMsg .. " lock-suspend"
local emojiPicker = home .. "/.local/bin/emoji-picker"
local appLauncher = home .. "/.local/bin/app-launcher"

-- Monitor enfocado, resuelto al pulsar la tecla.
local monitor = "$(hyprctl activeworkspace -j | jq -r '.monitor')"
local resizeAmount = 25

hl.config({
    binds = {
        workspace_back_and_forth = 1,
        allow_workspace_cycles = 1,
        pass_mouse_when_bound = 0,
    },
})

local mainMod = "SUPER"
local keycode = {
    LMB = "mouse:272",
    RMB = "mouse:273",
}

-- Gestión de ventanas
--- pantalla completa
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.window.fullscreen({ mode = 1 }))
--- cerrar ventana activa
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
--- matar ventana activa
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())
--- flotar ventana activa
hl.bind(mainMod .. " + SPACE", hl.dsp.window.float({ action = "toggle" }))
--- fijar ventana activa
hl.bind(mainMod .. " + ALT + SPACE", hl.dsp.window.pin())
--- alternar split
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- Abrir aplicaciones
--- terminal
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
--- terminal flotante
hl.bind(mainMod .. " + CTRL + RETURN", hl.dsp.exec_cmd("[float] " .. terminal))
--- btop en el workspace 5
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("[workspace 5] " .. terminal .. " zsh -ic btop"))
--- gestor de archivos
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("dolphin"))

-- Barra de estado y paneles
--- reiniciar la barra/shell (Super+B)
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(qsMsg .. " reload"))
--- mostrar/ocultar la barra
hl.bind(mainMod .. " + ALT + BACKSPACE", hl.dsp.exec_cmd(qsMsg .. " bar-toggle"))
--- lanzador de aplicaciones (Fuzzel; Super al soltar, ver launcher.lua)
-- hl.bind(mainMod .. " + SUPER_L", hl.dsp.exec_cmd(appLauncher), { release = true })
--- panel de media
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(qsMsg .. " media"))
--- monitor del sistema (CPU, RAM, temperatura y gráficas)
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd(qsMsg .. " system"))
--- panel derecho (centro de control: red, audio, bluetooth, brillo)
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(qsMsg .. " control-center"))
--- panel izquierdo (ajustes, paleta y atajos)
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(qsMsg .. " settings"))
--- selector de fondos
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(home .. "/.local/bin/wallpaper-select"))
--- bloquear pantalla
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd(lock))
--- portapapeles
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(qsMsg .. " clipboard"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(qsMsg .. " clipboard"))
--- selector de emojis
hl.bind(mainMod .. " + PERIOD", hl.dsp.exec_cmd(emojiPicker))
--- notas
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd(qsMsg .. " notes"))
--- todas las aplicaciones
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(appLauncher))
--- ajustes (antiguo panel izquierdo de Noctalia)
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd(qsMsg .. " settings"))
--- ayuda/atajos (antiguo tour de bienvenida)
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd(qsMsg .. " settings"))

-- Capturas y grabación
--- captura del monitor enfocado
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(screenshot .. " --now --monitor \"" .. monitor .. "\""))
--- captura de área
hl.bind(mainMod .. " + CTRL + SHIFT + S", hl.dsp.exec_cmd(screenshot .. " --area --monitor \"" .. monitor .. "\""))
--- grabar monitor
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd(screenrecord .. " toggle --monitor \"" .. monitor .. "\""))
--- grabar área
hl.bind(mainMod .. " + CTRL + SHIFT + R", hl.dsp.exec_cmd(screenrecord .. " toggle --area --monitor \"" .. monitor .. "\""))
--- captura de todos los monitores
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd(screenshot .. " --now --all"))
--- capturas con Print y selector de color
hl.bind("Print", hl.dsp.exec_cmd(screenshot .. " --area --monitor \"" .. monitor .. "\""))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(screenshot .. " --now --monitor \"" .. monitor .. "\""))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(scriptsDir .. "/color-pick.sh"))
--- grabar todos los monitores
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd(screenrecord .. " toggle --all"))

-- Workspace especial
--- mover al workspace especial
hl.bind(mainMod .. " + CTRL + S", hl.dsp.window.move({ workspace = "special" }))
--- alternar workspace especial
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special())

-- Volumen, brillo y media
--- volumen arriba
hl.bind("ALT + F12", hl.dsp.exec_cmd(scriptsDir .. "/volume.sh up"), { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(scriptsDir .. "/volume.sh up"), { locked = true, repeating = true })
--- volumen abajo
hl.bind("ALT + F11", hl.dsp.exec_cmd(scriptsDir .. "/volume.sh down"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(scriptsDir .. "/volume.sh down"), { locked = true, repeating = true })
--- silenciar
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(scriptsDir .. "/volume.sh mute"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(scriptsDir .. "/volume.sh mic-mute"), { locked = true })

--- multimedia (MPRIS con playerctl)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--- brillo arriba
hl.bind("ALT + F3", hl.dsp.exec_cmd(brightness .. " up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(brightness .. " up"), { locked = true, repeating = true })
--- brillo abajo
hl.bind("ALT + F2", hl.dsp.exec_cmd(brightness .. " down"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(brightness .. " down"), { locked = true, repeating = true })

-- Sistema
--- bloquear
hl.bind(mainMod .. " + SHIFT + ESCAPE", hl.dsp.exec_cmd(lock))
--- suspender
hl.bind(mainMod .. " + CTRL + ESCAPE", hl.dsp.exec_cmd(suspend))
--- apagar
hl.bind(mainMod .. " + CTRL + SHIFT + ESCAPE", hl.dsp.exec_cmd("shutdown now"))

-- Redimensionar, mover y enfocar ventanas
hl.bind(mainMod .. " + SHIFT + LEFT", hl.dsp.window.resize({ x = -resizeAmount, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + RIGHT", hl.dsp.window.resize({ x = resizeAmount, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + UP", hl.dsp.window.resize({ x = 0, y = -resizeAmount, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + DOWN", hl.dsp.window.resize({ x = 0, y = resizeAmount, relative = true }), { repeating = true })

hl.bind(mainMod .. " + CTRL + LEFT", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + RIGHT", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + UP", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + DOWN", hl.dsp.window.move({ direction = "d" }))

hl.bind(mainMod .. " + LEFT", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + RIGHT", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + UP", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + DOWN", hl.dsp.focus({ direction = "down" }))

-- Workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + CTRL + " .. key, hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Teclado numérico: workspaces 11-20
local numpad_keys = {
    "KP_End", "KP_Down", "KP_Next", "KP_Left", "KP_Begin",
    "KP_Right", "KP_Home", "KP_Up", "KP_Prior", "KP_Insert",
}

for index, key_name in ipairs(numpad_keys) do
    local workspace_id = tostring(index + 10)
    hl.bind(mainMod .. " + " .. key_name, hl.dsp.focus({ workspace = workspace_id }))
    hl.bind(mainMod .. " + CTRL + " .. key_name, hl.dsp.window.move({ workspace = workspace_id }))
    hl.bind(mainMod .. " + SHIFT + " .. key_name, hl.dsp.window.move({ workspace = workspace_id, follow = false }))
end

--- workspace anterior
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "prev" }))
--- selector de ventanas (antiguo overview)
hl.bind(mainMod .. " + SHIFT + TAB", hl.dsp.exec_cmd(qsMsg .. " switcher"))
hl.bind("ALT + Tab", hl.dsp.window.cycle_next())

--- focus siguiente workspace
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
--- workspace anterior
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Ratón
--- terminal flotante bajo un rectángulo seleccionado con Super+Shift+clic izquierdo
hl.bind(mainMod .. " + SHIFT + " .. keycode.LMB, scripts.dragStart, { mouse = true })
--- mover ventana con botón primario
hl.bind(mainMod .. " + " .. keycode.LMB, hl.dsp.window.drag(), { mouse = true })
--- redimensionar ventana con botón secundario
hl.bind(mainMod .. " + " .. keycode.RMB, hl.dsp.window.resize(), { mouse = true })
