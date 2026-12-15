local lsp_util = require "util.lsp"

local function set_keymaps()
  local opts = { noremap = true, silent = true }

  -- Editor
  vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
  vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")
  vim.keymap.set("x", "<leader>p", '"_dP')
  vim.keymap.set("n", "<C-s>", "<Cmd>w<CR>", opts)

  -- Close quickfix
  vim.keymap.set("n", "<leader>c", "<Cmd>cclose<CR>", opts)

  -- Clear search
  vim.keymap.set("n", "<Leader><Space>", ":noh<CR>", opts)

  -- Buffers & Tabs
  vim.keymap.set("n", "<leader>w", "<Cmd>BufferWipeout!<CR>", opts)
  vim.keymap.set("n", "<leader>ot", "<Cmd>tabnew %<cr>", opts)
  vim.keymap.set("n", "<leader>ct", "<Cmd>tabclose<cr>", opts)
  for i = 1, 9 do
    vim.keymap.set("n", "<leader>" .. i, "<Cmd>BufferGoto " .. i .. "<CR>", opts)
  end
  vim.keymap.set("n", "<S-h>", "<Cmd>BufferMovePrevious<CR>", opts)
  vim.keymap.set("n", "<S-l>", "<Cmd>BufferMoveNext<CR>", opts)

  -- Adjust pane size
  vim.keymap.set("n", "<S-Up>", "<cmd>resize +1<cr>", opts)
  vim.keymap.set("n", "<S-Down>", "<cmd>resize -1<cr>", opts)
  vim.keymap.set("n", "+", "<cmd>vertical resize +1<cr>", opts)
  vim.keymap.set("n", "_", "<cmd>vertical resize -1<cr>", opts)

  -- Toggle through command suggestions
  vim.cmd [[
    cnoremap <expr> <C-k> wildmenumode() ? "\<C-P>" : "\<Up>"
    cnoremap <expr> <C-j> wildmenumode() ? "\<C-N>" : "\<Down>"
  ]]

  -- Show all highlights
  vim.keymap.set("n", "<leader>hi", "<cmd>so $VIMRUNTIME/syntax/hitest.vim<cr><cr>", opts)

  -- Picker & Explorer (snacks.nvim)
  vim.keymap.set("n", "<C-p>", function()
    require("snacks").picker.smart()
  end, opts)
  vim.keymap.set("n", "<C-f>", function()
    require("snacks").picker.grep()
  end, opts)
  vim.keymap.set("n", "<Leader>e", function()
    require("snacks").explorer()
  end, opts)

  -- LSP
  vim.keymap.set("n", "<C-d>", lsp_util.smart_definition, opts)
  vim.keymap.set("n", "grr", function()
    require("snacks").picker.lsp_references()
  end, opts)
  vim.keymap.set("n", "<C-j>", function()
    vim.diagnostic.jump { count = 1, float = true }
  end)
  vim.keymap.set("n", "<C-k>", function()
    vim.diagnostic.jump { count = -1, float = true }
  end)
  vim.keymap.set("n", "<C-h>", function()
    vim.lsp.buf.hover { border = { " ", " ", " ", " ", " ", " ", " ", " " } }
  end, opts)
  vim.keymap.set("i", "<C-Space>", function()
    vim.lsp.completion.get()
  end, opts)

  -- Toggle inlay hints
  vim.keymap.set("n", "<leader>th", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
  end, opts)
end

return set_keymaps
