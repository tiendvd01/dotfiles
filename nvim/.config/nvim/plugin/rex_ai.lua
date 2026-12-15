vim.api.nvim_create_user_command("RexAI", function(opts)
  if opts.range > 0 then
    require("rex_ai").send(opts.args, opts.line1, opts.line2)
  else
    require("rex_ai").send(opts.args)
  end
end, {
  nargs = 1,
  range = true,
  complete = function(prefix)
    return vim.tbl_filter(function(agent)
      return vim.startswith(agent, prefix)
    end, { "claude", "codex" })
  end,
  desc = "Send the current file location to a floating Rex agent",
})
