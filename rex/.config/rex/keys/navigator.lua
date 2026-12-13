-- Seamless Ctrl+H/J/K/L between Rex panes and (n)vim splits (like vim-tmux-navigator).
-- If the focused pane runs vim/nvim, the key is passed through and the nvim plugin
-- (lua/rex_navigator.lua) moves between splits, calling `rex focus <dir>` at the edge.
-- Otherwise Rex focuses the neighbouring pane.

local passthrough = { nvim = true, vim = true, view = true, vi = true, tmux = true, fzf = true }

-- Key functions can't queue client actions directly, so go through an action.
rex.action{
  name = "navigate",
  title = "Navigate Pane",
  args = { direction = "string" },
  run = function(ctx, args)
    rex.client.queue("pane.focus." .. args.direction)
  end,
}

local function program_name(ctx)
  local ok, p = pcall(rex.block.call, "com.superlogical.terminal", "process", { block_id = ctx.block_id })
  local fg = ok and p and p.foreground
  if not fg then return nil end
  return (fg.argv0 or fg.name or ""):match("([^/]+)$")
end

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx, ev)
    if passthrough[program_name(ctx) or ""] then return false end -- let (n)vim handle it
    rex.invoke("navigate", { direction = dir })
    return true
  end)
end
