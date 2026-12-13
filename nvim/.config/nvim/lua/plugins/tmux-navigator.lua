-- Inside Rex (no tmux): rex-navigator (lua/rex_navigator.lua).
-- Inside tmux / elsewhere: vim-tmux-navigator.
local rex_nav = require("rex_navigator")

if rex_nav.enabled() then
  rex_nav.setup()
  local function nav(k)
    return function()
      rex_nav.navigate(k)
    end
  end
  return {
    {
      "LazyVim/LazyVim",
      keys = {
        { "<c-h>", nav("h"), mode = { "n", "t" }, desc = "Go to left window / Rex pane" },
        { "<c-j>", nav("j"), mode = { "n", "t" }, desc = "Go to lower window / Rex pane" },
        { "<c-k>", nav("k"), mode = { "n", "t" }, desc = "Go to upper window / Rex pane" },
        { "<c-l>", nav("l"), mode = { "n", "t" }, desc = "Go to right window / Rex pane" },
      },
    },
  }
end

return {
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
      { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
    },
  },
}
