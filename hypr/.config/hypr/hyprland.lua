-- Hyprland Lua config entrypoint.
-- Dotfiles del escritorio (paquete Stow `hypr`).

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

local modules = {
    "animations",
    "env",
    "general",
    "decoration",
    "cursor",
    "input",
    "device",
    "gesture",
    "layouts",
    "misc",
    "monitor",
    "workspace",
    "windowrule",
    "layerrule",
    "launcher",
    "exec",
    "bind",
}

for _, name in ipairs(modules) do
    require("config." .. name)
end
