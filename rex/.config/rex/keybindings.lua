-- tmux-style shortcuts (Ctrl+B, then the command key).
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>shift+4", "session.rename") -- $

for index = 1, 9 do
  rex.bind("ctrl+b>" .. index, "client.tab.goto", { index = index })
end

rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" }) -- %
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" }) -- "
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")

for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("ctrl+b>" .. direction, "pane.focus", { direction = direction })
  rex.bind("ctrl+b>ctrl+" .. direction, "pane.resize", { direction = direction })
end

-- Match vim-tmux-navigator when the foreground program does not handle the keys.
local navigator_programs = { vim = true, nvim = true, view = true, fzf = true, tmux = true }

local function uses_own_navigation(ctx)
  if not ctx.block_id then
    return false
  end
  local process = rex.block.call("com.superlogical.terminal", "process", {
    block_id = ctx.block_id,
  })
  local foreground = process and process.foreground
  return foreground and navigator_programs[foreground.name]
end

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if uses_own_navigation(ctx) then
      return false
    end
    return rex.session.focus_direction{ direction = direction, wrap = true } ~= nil
  end)
end

local function focus_last_pane(ctx)
  local view = rex.session.view{}
  if view and view.active_window_id then
    rex.call("focus_history.reverse", {
      session_id = ctx.session_id,
      window_id = view.active_window_id,
    })
  end
  return true
end

rex.bind("ctrl+b>;", focus_last_pane)
rex.bind("ctrl+\\", function(ctx)
  if uses_own_navigation(ctx) then
    return false
  end
  return focus_last_pane(ctx)
end)

rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>]", "pane.paste")
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>ctrl+l", "pane.send_key", { key = "ctrl+l" })
