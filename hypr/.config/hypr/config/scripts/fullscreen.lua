-- Oculta la barra del shell Quickshell cuando hay una ventana a pantalla completa en el
-- workspace de juego (10) o un juego conocido a pantalla completa; la restaura al salir.
local gaming_workspace = 10
local bar_hidden_for_fullscreen = false

local function is_fullscreen(window)
    return window ~= nil and (window.fullscreen or 0) >= 2
end

local function is_on_gaming_workspace(window)
    local workspace = window.workspace
    local id = type(workspace) == "table" and (workspace.id or workspace.name) or workspace
    return tonumber(id) == gaming_workspace
end

local function is_game_fullscreen(window)
    if not is_fullscreen(window) then
        return false
    end
    if is_on_gaming_workspace(window) then
        return true
    end

    local class = window.class or ""
    return class:match("^steam_app_") ~= nil
        or class:match("%.exe$") ~= nil
        or class:match("^Minecraft") ~= nil
        or class:match("minecraft") ~= nil
        or class:match("^com%.mojang%.minecraft") ~= nil
        or class == "Emulator"
end

local function sync_fullscreen_bar()
    local should_hide = is_game_fullscreen(hl.get_active_window())
    if should_hide == bar_hidden_for_fullscreen then
        return
    end
    bar_hidden_for_fullscreen = should_hide

    if should_hide then
        hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/qs-msg bar-hide")
    else
        hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/qs-msg bar-show")
    end
end

hl.on("window.fullscreen", sync_fullscreen_bar)
hl.on("window.active", sync_fullscreen_bar)
hl.on("workspace.active", sync_fullscreen_bar)
