hl.window_rule({
    match = { class = "^(org.kde.polkit-kde-authentication-agent-1)$" },
    float = true,
})

hl.window_rule({
    match = { class = "^(nm-connection-editor|blueman-manager)$" },
    float = true,
})

hl.window_rule({
    match = { class = "^(swayimg|Viewnior|pavucontrol|org.pulseaudio.pavucontrol)$" },
    float = true,
})

hl.window_rule({
    match = { class = "^(nwg-look|mpv|zoom|feh|qt6ct)$" },
    float = true,
})

hl.window_rule({
    match = { class = "^(pavucontrol|blueman-manager)$" },
    pin = true,
})

-- Apps que arrancan en su workspace al iniciar sesión.
-- Helium expone WM_CLASS "helium" (el binario es helium-browser); Legcord es
-- una app Electron y puede exponer "legcord" o "Legcord".
hl.window_rule({
    match = { class = "(?i)^(helium|helium-browser)$" },
    workspace = "2 silent",
})

hl.window_rule({
    match = { class = "(?i)^legcord$" },
    workspace = "6 silent",
})

hl.window_rule({
    match = { class = "^(Spotify)$" },
    workspace = "4 silent",
})

hl.window_rule({
    match = { class = "^(steam)$" },
    workspace = "7 silent",
})

hl.window_rule({
    match = { class = "^(.*lutris.*)$" },
    workspace = "7 silent",
})

hl.window_rule({
    match = { class = "^(steam_app_.*|.+\\.exe|Minecraft.*|.*minecraft.*|com\\.mojang\\.minecraft.*)$" },
    workspace = "10 silent",
})

hl.window_rule({
    match = { class = "^(steam_app_.*|.+\\.exe|Emulator)$" },
    opacity = "1 override 1 override",
})

hl.window_rule({
    match = { title = "Picture-in-Picture" },
    float = true,
    move = "100%-w-14 100%-h-7",
    pin = true,
})

hl.window_rule({
    match = { class = "preview-image" },
    float = true,
    move = "cursor -50% -50%",
})

hl.window_rule({
    match = { title = "Booru.*" },
    float = true,
    pin = true,
    move = "cursor -50% -50%",
})

hl.window_rule({
    match = { class = "^(grass)" },
    workspace = "9 silent",
})
