-- Shared helpers for the keybinding modules
local M = {}

M.prefix = "ctrl+b"

-- Bind a key after the prefix: M.bind("c", ...) → "ctrl+b>c"
function M.bind(key, action, args)
  rex.bind(M.prefix .. ">" .. key, action, args)
end

return M
