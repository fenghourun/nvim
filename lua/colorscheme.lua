local set_base_colors = require "theme.integrations.base"
local set_snacks = require "theme.integrations.snacks"
local set_barbar = require "theme.integrations.barbar"
local set_treesitter = require "theme.integrations.treesitter"
local set_git_signs = require "theme.integrations.gitsigns"
local set_which_key = require "theme.integrations.which-key"
local set_noice = require "theme.integrations.noice"
local set_scrollview = require "theme.integrations.scrollview"
local set_winbar = require "theme.winbar"

local function set_colorscheme()
  set_base_colors()
  set_git_signs()
  set_treesitter()
  set_barbar()
  set_snacks()
  set_which_key()
  set_noice()
  set_scrollview()
  set_winbar()
end

return set_colorscheme
