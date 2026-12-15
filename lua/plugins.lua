local function setup_plugins()
  local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

  if not vim.uv.fs_stat(lazypath) then
    vim.fn.system {
      "git",
      "clone",
      "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      "--branch=stable",
      lazypath,
    }
  end

  vim.o.runtimepath = lazypath .. "," .. vim.o.runtimepath

  local coding_plugins = require "plugins.coding.init"
  local lsp_plugins = require "plugins.lsp.init"
  local ui_plugins = require "plugins.ui.init"

  require("lazy").setup({
    ui_plugins,
    coding_plugins,
    lsp_plugins,
  }, {
    change_detection = {
      notify = false,
    },
    performance = {
      rtp = {
        disabled_plugins = {
          "gzip",
          "matchit",
          "netrwPlugin",
          "tarPlugin",
          "tohtml",
          "tutor",
          "zipPlugin",
        },
      },
    },
  })
end

return setup_plugins
