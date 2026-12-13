-- Sessions
local b = require("util").bind

b("s", "session.switch")
b("shift+4", "session.rename")   -- $
b("shift+9", "session.previous") -- (
b("shift+0", "session.next")     -- )
b("shift+n", "session.new")
