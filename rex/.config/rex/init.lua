-- Rex keybindings — tmux style (prefix Ctrl+B), mirrors ~/.tmux.conf
-- Apply: rex config reload  |  Check: rex config check && rex keymap

local P = "ctrl+b>"
local function b(key, action, args) rex.bind(P .. key, action, args) end

-- Press Ctrl+B twice to send Ctrl+B to the terminal
b("ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- ── Tab (window trong tmux) ─────────────────────────────────
b("c", "client.tab.new")
b("n", "client.tab.next")
b("p", "client.tab.previous")
b(",", "client.tab.rename")
b("shift+7", "client.tab.close")
b("w", "session.switch")
for i = 1, 9 do b(tostring(i), "client.tab.goto", { index = i }) end
b("shift+,", "client.tab.move.backward") -- <
b("shift+.", "client.tab.move.forward")  -- >
b("shift+1", "pane.move_to_new_tab")

-- ── Session ─────────────────────────────────────────────────
b("s", "session.switch")
b("shift+4", "session.rename")      -- $
b("shift+9", "session.previous")
b("shift+0", "session.next")        -- )
b("shift+n", "session.new")

-- ── Split pane ──────────────────────────────────────────────
b("shift+5", "pane.split", { direction = "right" }) -- %
b("shift+'", "pane.split", { direction = "down" })  -- "
b("shift+\\", "pane.split.right")
b("-", "pane.split.down")

-- ── Focus navigation (vim)───────────────────────────────────
b("h", "pane.focus.left")
b("j", "pane.focus.down")
b("k", "pane.focus.up")
b("l", "pane.focus.right")
b("left", "pane.focus.left")
b("down", "pane.focus.down")
b("up", "pane.focus.up")
b("right", "pane.focus.right")
b("o", "pane.focus_next")
b(";", "pane.focus_previous")

-- Swap/move panes
b("shift+h", "pane.move.left")
b("shift+j", "pane.move.down")
b("shift+k", "pane.move.up")
b("shift+l", "pane.move.right")

-- ── Other panes ──────────────────────────────────────────────
b("z", "pane.zoom")
b("x", "pane.close")
b("shift+x", "pane.close_others")
b("=", "pane.balance")
b("f", "pane.new_floating")
b("shift+f", "pane.float")
b("g", "pane.go_to")
b("d", "pane.go_to_directory")

-- ── Resize mode: Ctrl+B r, then h/j/k/l (shift = big step), Esc/Enter to exit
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

-- ── Copy mode (vi) ──────────────────────────────────────────
b("[", "pane.copy_mode.enter")
b("]", "pane.paste")
b("/", "client.find.open")

-- ── Utilities ────────────────────────────────────────────────
b("shift+r", "client.config.reload")
b("shift+;", "client.palette.toggle") -- :
b("e", "client.sidebar.toggle")
b("a", "client.sidebar.activity.toggle")
b("t", "client.quick_terminal.toggle")
b("shift+[", "client.prompt.previous") -- {
b("shift+]", "client.prompt.next")     -- }

-- Shortcuts without prefix (Alt)
rex.bind("alt+e", "client.quick_terminal.toggle") -- like the M-e popup in tmux

-- ── Which-key: Ctrl+B Space (or Ctrl+B ?) opens a menu of every prefix key
-- The menu is built from rex.bindings(), so it always matches the binds above.
local pretty = {
  ["shift+5"] = "%", ["shift+'"] = '"', ["shift+\\"] = "|", ["shift+7"] = "&",
  ["shift+1"] = "!", ["shift+4"] = "$", ["shift+9"] = "(", ["shift+0"] = ")",
  ["shift+,"] = "<", ["shift+."] = ">", ["shift+;"] = ":", ["shift+["] = "{",
  ["shift+]"] = "}", ["shift+/"] = "?",
}
local function label(k)
  if pretty[k] then return pretty[k] end
  return (k:gsub("^shift%+(%a)$", string.upper))
end

local function icon_for(action)
  if action:find("^session") then return "server" end
  if action:find("^client%.tab") then return "tag" end
  if action:find("^pane%.split") then return "plus" end
  if action:find("^pane") then return "terminal" end
  return "gear"
end

-- rex.bindings() only works while the file loads → snapshot the list here
local items, map = {}, {}
for i, bd in ipairs(rex.bindings()) do
  local k = bd.key:match("^ctrl%+b>(.+)$")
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
b("space", "which_key")
b("shift+/", "which_key")
