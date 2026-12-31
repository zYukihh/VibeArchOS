-- Monitor principal (izquierda)
hl.monitor({
    output = "DP-1",
    mode = "1920x1080@144.0",
    position = "0x0",
    scale = 1,
    bitdepth = 10,
    vrr = 0,
})

-- Monitor vertical (derecha)
hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@60.0",
    position = "1920x0",
    scale = 1,
    bitdepth = 10,
    cm = "hdr",
    vrr = 0,
    transform = 3,
})
