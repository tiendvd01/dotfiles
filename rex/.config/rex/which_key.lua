-- Which-key: Ctrl+B Space (or Ctrl+B ?) opens a menu of every prefix key.
-- Built from rex.bindings(), so require this module LAST in init.lua.
local util = require("util")

local pretty = {
  ["shift+5"] = "%", ["shift+'"] = '"', ["shift+\\"] = "|", ["shift+7"] = "&",
  ["shift+1"] = "!", ["shift+4"] = "$", ["shift+9"] = "(", ["shift+0"] = ")",
  ["shift+,"] = "<", ["shift+."] = ">", ["shift+;"] = ":", ["shift+["] = "{",
  ["shift+]"] = "}", ["shift+/"] = "?",
}

local function label(k)
  return pretty[k] or (k:gsub("^shift%+(%a)$", string.upper))
end

local function icon_for(action)
  if action:find("^session") then return "server" end
  if action:find("^client%.tab") then return "tag" end
  if action:find("^pane%.split") then return "plus" end
  if action:find("^pane") then return "terminal" end
  return "gear"
end

-- rex.bindings() only works while the config loads → snapshot it now
local items, map = {}, {}
local pat = "^" .. util.prefix:gsub("%+", "%%+") .. ">(.+)$"
for i, bd in ipairs(rex.bindings()) do
  local k = bd.key:match(pat)
  if k and type(bd.action) == "string" then
    local id = tostring(i)
    map[id] = { action = bd.action, args = bd.args }
    local a = bd.args and next(bd.args) and
      (" " .. tostring(bd.args.direction or bd.args.name or bd.args.index or bd.args.key or "")) or ""
    items[#items + 1] = {
      id = id, title = bd.action .. a, detail = label(k), icon = icon_for(bd.action),
    }
  end
end

rex.action{
  name = "which_key",
  title = "Which Key: Ctrl+B",
  run = function(ctx, args)
    local id = rex.ui.pick{ title = "Ctrl+B …", placeholder = "Filter keys / actions", items = items }
    if id == nil then return end
    local bd = map[id]
    rex.client.queue(bd.action, bd.args)
  end,
}

util.bind("space", "which_key")
util.bind("shift+/", "which_key")
