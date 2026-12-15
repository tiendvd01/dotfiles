local M = {}

local agents = { claude = "Claude Code", codex = "Codex" }
local terminals = {}
local sending = false

local function notify(message, level)
  vim.notify(message, level, { title = "Rex AI" })
end

local function rex(session, method, args)
  local thread = coroutine.running()
  local command = { "rex", "--autostart=false", "--timeout", "5s", "api", "call", "-s", session, method }
  local opts = { text = true, timeout = 6000 }
  if args then
    command[#command + 1] = "-"
    opts.stdin = vim.json.encode(args)
  end

  vim.system(command, opts, vim.schedule_wrap(function(result)
    local ok, err = coroutine.resume(thread, result)
    if not ok then
      notify(err, vim.log.levels.ERROR)
    end
  end))

  local result = coroutine.yield()
  if result.code ~= 0 then
    local detail = vim.trim(result.stderr or "")
    error(detail ~= "" and detail or string.format("%s failed (exit %d)", method, result.code), 0)
  end
  return vim.json.decode(result.stdout, { luanil = { object = true, array = true } })
end

local function find_layer(window, id)
  for _, layer in ipairs(window.layers) do
    for _, block in ipairs(layer.blocks or {}) do
      if block.block_id == id then
        return layer
      end
    end
  end
end

local function show_agent(origin, agent, cwd, reference)
  local view = rex(origin, "session.view")
  local window = vim.iter(view.windows or {}):find(function(candidate)
    return find_layer(candidate, origin) ~= nil
  end)
  if not window then
    error("This Neovim pane is no longer in a Rex window", 0)
  end

  local session = view.session_id
  local key = table.concat({ window.window_id, agent, cwd }, "\n")
  local block = terminals[key]
  local layer = block and find_layer(window, block)
  local prompt = "File reference: " .. reference

  if layer and layer.kind == "floating" then
    local process = rex(session, "block.method", { block_id = block, method = "process" })
    if not process.last_exit then
      rex(session, "session.set_layer_state", { layer_id = layer.layer_id, state = "normal", focus = true })
      rex(session, "block.event", { block_id = block, event = { type = "paste", payload = { text = prompt .. " " } } })
      return
    end
  end

  local created = rex(session, "session.new_layer", {
    window_id = window.window_id,
    focus = true,
    bounds = { 0.1, 0.1, 0.8, 0.8 },
    layout = {
      block = {
        label = agents[agent],
        flavor = "com.superlogical.terminal.shell",
        options = {
          cwd = cwd,
          shell = "/bin/zsh",
          login = true,
          interactive = true,
          command = { agent, prompt },
        },
      },
    },
  })
  terminals[key] = created.block_ids[1]
end

function M.send(agent, first, last)
  if not agents[agent] then
    return notify("Choose claude or codex", vim.log.levels.WARN)
  end
  local origin = vim.env.REX_BLOCK
  if not origin or origin == "" or vim.fn.executable("rex") == 0 then
    return notify("Open Neovim in a Rex terminal to use Rex AI", vim.log.levels.WARN)
  end
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    return notify("Open a file to send its location", vim.log.levels.WARN)
  end
  if sending then
    return notify("A reference is already being sent", vim.log.levels.WARN)
  end

  local mode = vim.fn.mode()
  if not first and (mode == "v" or mode == "V" or mode == "\22") then
    first, last = vim.fn.line("v"), vim.fn.line(".")
  end
  local reference = vim.fn.strtrans(path)
  if first and first ~= last then
    reference = string.format("%s:%d-%d", reference, math.min(first, last), math.max(first, last))
  elseif first then
    reference = string.format("%s:%d", reference, first)
  else
    reference = string.format("%s:%d:%d", reference, vim.fn.line("."), vim.fn.col("."))
  end

  local cwd = vim.fn.getcwd()
  local root = vim.fs.root(path, ".git") or (vim.fs.relpath(cwd, path) and cwd) or vim.fs.dirname(path)
  sending = true
  coroutine.wrap(function()
    local ok, err = pcall(show_agent, origin, agent, root, reference)
    sending = false
    if not ok then
      notify(err, vim.log.levels.ERROR)
    end
  end)()
end

return M
