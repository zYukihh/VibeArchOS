-- Terminal flotante bajo un rectángulo dibujado con Super+Shift+clic izquierdo.
-- Al soltar (cualquier tecla o el botón) se lanza Kitty con ese tamaño/posición.
local M = {}

local start_x = 0
local start_y = 0
local start_monitor = nil
local is_dragging = false

local function cursor_on_monitor()
    local cursor = hl.get_cursor_pos()
    local monitor = cursor and hl.get_monitor_at_cursor()
    if not cursor or not monitor then
        return nil
    end
    return cursor, monitor, cursor.x - monitor.position.x, cursor.y - monitor.position.y
end

function M.start()
    local _, monitor, x, y = cursor_on_monitor()
    if not monitor or not x or not y then
        return
    end

    start_x = x
    start_y = y
    start_monitor = monitor.name
    is_dragging = true
end

function M.finish()
    if not is_dragging then
        return
    end

    is_dragging = false

    local _, monitor, cursor_x, cursor_y = cursor_on_monitor()
    if not monitor or monitor.name ~= start_monitor then
        return
    end

    local x = math.min(start_x, cursor_x)
    local y = math.min(start_y, cursor_y)
    local w = math.max(1, math.abs(start_x - cursor_x))
    local h = math.max(1, math.abs(start_y - cursor_y))

    hl.dispatch(
        hl.dsp.exec_cmd("kitty", {
            float = true,
            move = { x, y },
            size = { w, h },
        })
    )
end

-- { release = true } no funciona para modificadores; termina al soltar una tecla.
hl.on("input.keyboard.key", function(_, _, state)
    if state ~= 0 or not is_dragging then
        return
    end
    M.finish()
end)

return M
