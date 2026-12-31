-- Hyprland mínimo para el greeter propio (qs-greeter) lanzado por greetd.
-- Solo composita la superficie a pantalla completa de Quickshell; no hay
-- ventanas, atajos ni decoración. El greeter se comunica con greetd por
-- GREETD_SOCK y lanza la sesión elegida (Hyprland, Plasma, …).

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "qs-greeter")

hl.config({
    general = {
        border_size = 0,
        gaps_in = 0,
        gaps_out = 0,
        resize_on_border = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = false,
        shadow = {
            enabled = false,
        },
        blur = {
            enabled = false,
        },
    },
    animations = {
        enabled = false,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        enable_swallow = false,
        focus_on_activate = false,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
    },
    input = {
        kb_rules = "evdev",
        kb_model = "pc105",
        kb_layout = "es,us",
        kb_variant = "",
        kb_options = "grp:alt_shift_toggle",
        repeat_rate = 50,
        repeat_delay = 300,
        numlock_by_default = 1,
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = 1,
            tap_to_click = 1,
        },
    },
    cursor = {
        enable_hyprcursor = false,
    },
})

hl.on("hyprland.start", function()
    -- Config del greeter en /etc/xdg/quickshell/qs-greeter (o QS_GREETER_PATH).
    local greeter = os.getenv("QS_GREETER_PATH") or "/etc/xdg/quickshell/qs-greeter"
    hl.exec_cmd("qs -n -p " .. greeter)
end)
