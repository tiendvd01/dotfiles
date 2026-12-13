-- Resize mode: Ctrl+B r, then h/j/k/l (shift = big step), Esc/Enter/q to exit
local b = require("util").bind

rex.mode("resize", { exclusive = true })
b("r", "client.mode.enter", { name = "resize" })

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right",
                        left = "left", down = "down", up = "up", right = "right" }) do
  rex.bind("resize/" .. key, "pane.resize", { direction = dir })
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = dir, amount = 15 })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")
