-- Swayimg v5.x configuration in the Dux dark purple palette.
-- Palette: bg #141218, surface #211f24, text #e6e0e9, accent #d0bcff, edge #4f378b.

-- General
swayimg.mode = "viewer"
swayimg.antialiasing = true
swayimg.decoration = false
swayimg.overlay = false
swayimg.exif_orientation = true

-- Image list: browse adjacent images in the same folder when opened from Thunar
swayimg.imagelist.order = "numeric"
swayimg.imagelist.adjacent = true
swayimg.imagelist.fsmon = true

-- Text overlay
swayimg.text.visible = true
swayimg.text.font = "RecMonoLinear Nerd Font Mono"
swayimg.text.size = 16
swayimg.text.padding = 10
swayimg.text.color = 0xffe6e0e9
swayimg.text.background = 0xcc141218
swayimg.text.shadow = 0x00000000
swayimg.text.timeout = 4
swayimg.text.status_timeout = 3

-- Viewer mode
swayimg.viewer.default_scale = "optimal"
swayimg.viewer.default_position = "center"
swayimg.viewer.loop = true
swayimg.viewer.mark_color = 0xffd0bcff
swayimg.viewer.set_window_background(0xff141218)
swayimg.viewer.set_image_chessboard(20, 0xff211f24, 0xff2b292f)

swayimg.viewer.on_key("q", function()
    swayimg.exit()
end)

swayimg.viewer.on_key("g", function()
    swayimg.mode = "gallery"
end)

swayimg.viewer.on_key("n", function()
    swayimg.viewer.open("next")
end)

swayimg.viewer.on_key("space", function()
    swayimg.viewer.open("next")
end)

swayimg.viewer.on_key("p", function()
    swayimg.viewer.open("prev")
end)

swayimg.viewer.on_key("h", function()
    local pos = swayimg.viewer.get_position()
    swayimg.viewer.set_abs_position(pos.x + 40, pos.y)
end)

swayimg.viewer.on_key("l", function()
    local pos = swayimg.viewer.get_position()
    swayimg.viewer.set_abs_position(pos.x - 40, pos.y)
end)

swayimg.viewer.on_key("k", function()
    local pos = swayimg.viewer.get_position()
    swayimg.viewer.set_abs_position(pos.x, pos.y + 40)
end)

swayimg.viewer.on_key("j", function()
    local pos = swayimg.viewer.get_position()
    swayimg.viewer.set_abs_position(pos.x, pos.y - 40)
end)

swayimg.viewer.on_key("r", function()
    swayimg.viewer.rotate(90)
end)

swayimg.viewer.on_key("Shift+r", function()
    swayimg.viewer.rotate(270)
end)

-- Gallery mode
swayimg.gallery.thumb_size = 200
swayimg.gallery.aspect = "fill"
swayimg.gallery.padding_size = 6
swayimg.gallery.border_size = 2
swayimg.gallery.border_color = 0xffd0bcff
swayimg.gallery.selected_scale = 1.08
swayimg.gallery.selected_color = 0xff4f378b
swayimg.gallery.unselected_color = 0xff211f24
swayimg.gallery.window_color = 0xff141218

swayimg.gallery.on_key("q", function()
    swayimg.exit()
end)

swayimg.gallery.on_key("g", function()
    swayimg.mode = "viewer"
end)

swayimg.gallery.on_key("h", function()
    swayimg.gallery.select("left")
end)

swayimg.gallery.on_key("j", function()
    swayimg.gallery.select("down")
end)

swayimg.gallery.on_key("k", function()
    swayimg.gallery.select("up")
end)

swayimg.gallery.on_key("l", function()
    swayimg.gallery.select("right")
end)
