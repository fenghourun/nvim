-- Enable Lua module bytecode caching for faster startup
vim.loader.enable()

-- Disable unused legacy remote-plugin providers (avoids ~140ms python3 probe)
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0

-- Leader must be set before lazy.nvim loads plugin keymaps
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local set_colorscheme = require "colorscheme"
local set_options = require "options"
local set_autocmds = require "confs.autocmds"
local set_keymaps = require "confs.keymaps"
local setup_plugins = require "plugins"
require "confs.commands"

set_colorscheme()
set_options()
set_autocmds()
set_keymaps()
setup_plugins()
