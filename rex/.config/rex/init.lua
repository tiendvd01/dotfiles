-- Rex config — tmux-style keybindings (prefix Ctrl+B), mirrors ~/.tmux.conf
-- Apply: rex config reload  |  Check: rex config check && rex keymap

require("keys.tabs")
require("keys.sessions")
require("keys.panes")
require("keys.resize")
require("keys.copy")
require("keys.misc")
require("keys.navigator")

require("which_key") -- must be last: it snapshots the bindings above
