-- Utilities and shortcuts without the prefix
local b = require("util").bind

b("shift+r", "client.config.reload")
b("shift+;", "client.palette.toggle")    -- :
b("e", "client.sidebar.toggle")
b("a", "client.sidebar.activity.toggle")
b("t", "client.quick_terminal.toggle")
b("shift+[", "client.prompt.previous")   -- {
b("shift+]", "client.prompt.next")       -- }

rex.bind("alt+e", "client.quick_terminal.toggle") -- like the M-e popup in tmux
