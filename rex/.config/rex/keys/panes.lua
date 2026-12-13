-- Panes: split, focus, move, misc
local b = require("util").bind

-- Split
b("shift+5", "pane.split", { direction = "right" }) -- %
b("shift+'", "pane.split", { direction = "down" })  -- "
b("shift+\\", "pane.split.right")                   -- |
b("-", "pane.split.down")

-- Focus (vim + arrows)
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right",
                        left = "left", down = "down", up = "up", right = "right" }) do
  b(key, "pane.focus." .. dir)
end
b("o", "pane.focus_next")
b(";", "pane.focus_previous")

-- Move
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  b("shift+" .. key, "pane.move." .. dir)
end

-- Misc
b("z", "pane.zoom")
b("x", "pane.close")
b("shift+x", "pane.close_others")
b("=", "pane.balance")
b("f", "pane.new_floating")
b("shift+f", "pane.float")
b("g", "pane.go_to")
b("d", "pane.go_to_directory")
