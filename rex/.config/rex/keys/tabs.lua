-- Tabs (windows in tmux)
local b = require("util").bind

b("ctrl+b", "pane.send_key", { key = "ctrl+b" }) -- press twice to send Ctrl+B
b("c", "client.tab.new")
b("n", "client.tab.next")
b("p", "client.tab.previous")
b(",", "client.tab.rename")
b("shift+7", "client.tab.close")          -- &
b("w", "session.switch")
for i = 1, 9 do b(tostring(i), "client.tab.goto", { index = i }) end
b("shift+,", "client.tab.move.backward")  -- <
b("shift+.", "client.tab.move.forward")   -- >
b("shift+1", "pane.move_to_new_tab")      -- !
