-- rex-navigator: vim-tmux-navigator for Rex.
-- Ctrl+H/J/K/L moves between nvim splits; at the edge it hands off to Rex
-- with `rex focus <dir>`. The Rex side (keys/navigator.lua) passes these keys
-- through to nvim when nvim is the foreground program.
local M = {}

local dirs = {
  h = "left",
  j = "down",
  k = "up",
  l = "right",
}

M.config = {
  save_on_switch = false, -- :update before leaving nvim
  disable_when_zoomed = false, -- reserved, Rex zoom state isn't queried
}

function M.enabled()
  return vim.env.REX_BLOCK ~= nil and vim.env.TMUX == nil and vim.fn.executable("rex") == 1
end

local function rex_focus(dir)
  if M.config.save_on_switch then
    pcall(vim.cmd, "silent! update")
  end
  vim.system({ "rex", "focus", dir }, { text = true }, function(res)
    if res.code ~= 0 and res.stderr and res.stderr ~= "" then
      vim.schedule(function()
        vim.notify("rex focus " .. dir .. ": " .. vim.trim(res.stderr), vim.log.levels.DEBUG)
      end)
    end
  end)
end

--- Move one window in direction `key` (h/j/k/l); hand off to Rex at the edge.
function M.navigate(key)
  local win = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. key)
  if vim.api.nvim_get_current_win() == win then
    rex_focus(dirs[key])
  end
end

function M.setup(opts)
  M.config = vim.tbl_extend("force", M.config, opts or {})
  for key, dir in pairs(dirs) do
    local name = "RexNavigate" .. dir:sub(1, 1):upper() .. dir:sub(2)
    vim.api.nvim_create_user_command(name, function()
      M.navigate(key)
    end, {})
  end
end

return M
