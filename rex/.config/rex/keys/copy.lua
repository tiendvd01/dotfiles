-- Copy mode (vi) and search
local b = require("util").bind

b("[", "pane.copy_mode.enter")
b("]", "pane.paste")
b("/", "client.find.open")
