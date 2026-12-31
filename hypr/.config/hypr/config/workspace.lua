-- Workspace especial: ventanas al 95% de escala.
hl.workspace_rule({
    workspace = "special:special",
    layout_opts = {
        special_scale_factor = 0.95,
    },
})

-- Si se abre el workspace especial vacío, lanza una terminal Kitty.
hl.on("workspace.created", function(ws)
    if ws and ws.is_empty and (ws.name == "special:special" or ws.addressable_name == "special:special") then
        hl.exec_cmd("kitty")
    end
end)

-- Monitor de 27" como principal; workspace 10 en el monitor vertical.
hl.workspace_rule({ workspace = "1", monitor = "DP-1", default = true, persistent = true })
hl.workspace_rule({ workspace = "10", monitor = "HDMI-A-1", default = true })
hl.config({ cursor = { default_monitor = "DP-1" } })
