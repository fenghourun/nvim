local lazydev = require "plugins.lsp.lazydev"
local mason = require "plugins.lsp.mason"
local treesitter_context = require "plugins.lsp.nvim-treesitter-context"
local treesitter = require "plugins.lsp.nvim-treesitter"

return {
  treesitter,
  treesitter_context,
  mason,
  {
    "mason-org/mason-lspconfig.nvim",
    event = "VeryLazy",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    -- Installs the listed servers via Mason, then auto-enables them with
    -- vim.lsp.enable() (mason-lspconfig `automatic_enable` defaults to true).
    opts = {
      ensure_installed = {
        "pyright",
        "ruff",
        "rust_analyzer",
        "biome",
        "ts_ls",
        "terraformls",
        "gh_actions_ls",
        "prismals",
        "bashls",
        "stylelint_lsp",
        "vimls",
        "dockerls",
        "cssls",
        "somesass_ls",
        "taplo",
        "lua_ls",
        "jsonls",
      },
    },
    config = function(_, opts)
      -- Tune rust_analyzer for fast startup and comprehension across large multi-crate workspaces
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            cargo = {
              buildScripts = { enable = true },
              targetDir = true,
            },
            procMacro = { enable = true },
            cachePriming = { enable = false },
            check = {
              workspace = false,
              allTargets = false,
            },
            files = {
              excludeDirs = {
                ".git",
                "target",
                "node_modules",
                "data",
                "sources",
                "web",
                "research",
                "studies",
                "config",
              },
            },
            workspace = {
              symbol = {
                search = { kind = "all_symbols" },
              },
            },
            inlayHints = {
              chainingHints = { enable = true },
              typeHints = { enable = true },
              parameterHints = { enable = true },
              closingBraceHints = { enable = false },
              bindingModeHints = { enable = false },
            },
          },
        },
      })

      require("mason-lspconfig").setup(opts)
      -- Re-trigger Neovim's LSP FileType hook for buffers already open when
      -- VeryLazy fires so LSP attaches without blocking initial startup.
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= "" then
          pcall(vim.api.nvim_exec_autocmds, "FileType", {
            buffer = buf,
            group = "nvim.lsp.enable",
          })
        end
      end
    end,
  },
  lazydev,
  {
    "folke/ts-comments.nvim",
    opts = {},
    event = "VeryLazy",
  },
  {
    "folke/trouble.nvim",
    opts = {},
    cmd = "Trouble",
    keys = {
      {
        "<leader>xx",
        "<cmd>Trouble diagnostics toggle<cr>",
        desc = "Diagnostics (Trouble)",
      },
      {
        "<leader>xX",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        desc = "Buffer Diagnostics (Trouble)",
      },
      {
        "<leader>cs",
        "<cmd>Trouble symbols toggle focus=false win.position=right<cr>",
        desc = "Symbols outline (Trouble)",
      },
      {
        "<leader>cl",
        "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
        desc = "LSP Definitions / references / ... (Trouble)",
      },
      {
        "<leader>xL",
        "<cmd>Trouble loclist toggle<cr>",
        desc = "Location List (Trouble)",
      },
      {
        "<leader>xQ",
        "<cmd>Trouble qflist toggle<cr>",
        desc = "Quickfix List (Trouble)",
      },
    },
  },
}
