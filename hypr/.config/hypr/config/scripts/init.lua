local M = {}

local drag = require("config.scripts.drag")

require("config.scripts.fullscreen")

M.dragStart = drag.start
M.dragEnd = drag.finish

return M
