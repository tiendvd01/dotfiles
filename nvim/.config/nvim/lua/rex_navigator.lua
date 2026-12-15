local M = {}

local directions = { h = "left", j = "down", k = "up", l = "right", p = "previous" }
local moving = false

local focus_pane = [[
  local attached, err = rex.call("session.attach", { session_id = rex.session_id })
  assert(attached, err)
  for _, window in ipairs(attached.view.windows) do
    if window.window_id == attached.view.active_window_id and window.focused_block_id == rex.block_id then
      if rex.args.direction == "previous" then
        local result, history_error = rex.call("focus_history.reverse", {
          session_id = rex.session_id,
          window_id = window.window_id,
        })
        assert(result, history_error)
      else
        local result, focus_error = rex.session.focus_direction{ direction = rex.args.direction, wrap = true }
        assert(result, focus_error)
      end
      return
    end
  end
]]

function M.in_rex()
  return vim.startswith(vim.env.REX_BLOCK or "", "block:") and (vim.env.TMUX or "") == ""
end

local function navigate(key)
  local current = vim.fn.winnr()
  local target = vim.fn.winnr(key == "p" and "#" or key)
  if target > 0 and target ~= current then
    vim.cmd.wincmd(key)
    return
  end

  if moving then
    return
  end
  if vim.fn.executable("rex") == 0 then
    vim.notify("Cannot find the rex command", vim.log.levels.WARN, { title = "Rex Navigator" })
    return
  end

  local block = vim.env.REX_BLOCK
  local command = {
    "rex", "--autostart=false", "--timeout", "2s",
    "do", "-s", block, "-b", block, "-e", focus_pane,
    "--args", vim.json.encode({ direction = directions[key] }),
  }
  moving = true
  vim.system(command, { text = true, timeout = 2500 }, vim.schedule_wrap(function(result)
    moving = false
    if result.code ~= 0 then
      local detail = vim.trim(result.stderr or "")
      vim.notify(detail ~= "" and detail or "Could not switch Rex panes", vim.log.levels.WARN, { title = "Rex Navigator" })
    end
  end))
end

function M.setup()
  if not M.in_rex() then
    return
  end
  for key, direction in pairs(directions) do
    local lhs = key == "p" and "<C-\\>" or "<C-" .. key .. ">"
    vim.keymap.set("n", lhs, function()
      navigate(key)
    end, { silent = true, desc = "Navigate " .. direction .. " in Neovim or Rex" })
  end
end

return M
