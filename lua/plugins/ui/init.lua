local gitsigns = require "plugins.ui.gitsigns"

return {
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      messages = {
        enabled = true,
        view = "notify",
        view_error = "notify",
        view_warn = "notify",
        view_history = "messages",
        view_search = "virtualtext",
      },
      views = {
        mini = {
          timeout = 5000,
        },
        hover = {
          border = {
            style = "none",
            padding = { 1, 2 },
          },
          win_options = {
            winhighlight = {
              Normal = "NormalFloat",
              FloatBorder = "FloatBorder",
            },
          },
        },
      },
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
        progress = {
          enabled = true,
        },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        inc_rename = false,
        lsp_doc_border = false,
      },
    },
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
  },
  gitsigns,
  {
    "echasnovski/mini.nvim",
    version = "*",
    event = "VeryLazy",
    config = function()
      local mini_icons = require "mini.icons"
      mini_icons.setup()
      mini_icons.mock_nvim_web_devicons()
    end,
  },
  {
    "romgrk/barbar.nvim",
    event = "VeryLazy",
    dependencies = { "echasnovski/mini.nvim" },
    init = function()
      vim.g.barbar_auto_setup = false
    end,
    opts = {
      icons = {
        buffer_index = false,
        buffer_number = false,
        filetype = {
          custom_colors = false,
          enabled = true,
        },
        separator_at_end = false,
      },
    },
  },
  {
    "catgoose/nvim-colorizer.lua",
    event = "VeryLazy",
    opts = {
      filetypes = { "*" },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    config = function()
      require "plugins.ui.lualine"()
    end,
  },
  {
    "dstein64/nvim-scrollview",
    event = "VeryLazy",
  },
}
