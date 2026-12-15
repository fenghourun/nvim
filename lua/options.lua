local function set_options()
  vim.diagnostic.config {
    underline = true,
    virtual_text = false,
    signs = true,
    update_in_insert = false,
    float = {
      border = { " ", " ", " ", " ", " ", " ", " ", " " },
    },
  }

  vim.wo.wrap = true

  -- Folding
  function _G.customFoldText()
    -- Show the folded block's first line so it's obvious what is collapsed,
    -- then a marker + line count so a fold is unmistakable at a glance.
    local start_line = vim.fn.getline(vim.v.foldstart)
    -- Expand tabs so the folded line keeps the surrounding indentation.
    start_line = start_line:gsub("\t", string.rep(" ", vim.o.tabstop))
    local line_count = vim.v.foldend - vim.v.foldstart + 1
    return start_line .. "  ⋯  " .. line_count .. " lines "
  end

  vim.opt.foldtext = "v:lua.customFoldText()"
  vim.opt.foldmethod = "indent"
  vim.opt.foldminlines = 1
  vim.opt.foldlevelstart = 99

  -- Global statusline
  vim.opt.laststatus = 3

  -- Transparent popup menus
  vim.o.pumblend = 5

  -- Completion (native 0.12 LSP completion)
  vim.opt.completeopt = { "menu", "menuone", "noselect", "popup" }

  -- Stay in sync with external file changes (e.g. agents editing on disk)
  vim.opt.autoread = true
  vim.opt.updatetime = 250

  -- Search
  vim.opt.ignorecase = true
  vim.opt.smartcase = true
  vim.opt.hlsearch = true
  vim.opt.incsearch = true

  vim.opt.termguicolors = true
  vim.opt.backspace = "indent,eol,start"
  vim.opt.number = true
  vim.opt.relativenumber = true
  vim.opt.cursorline = true

  -- Tabs and spaces
  vim.opt.tabstop = 2
  vim.opt.shiftwidth = 2
  vim.opt.expandtab = true
  vim.opt.smartindent = true

  -- Chars
  vim.opt.encoding = "utf-8"
  vim.opt.fillchars = { eob = " ", fold = " " }

  vim.opt.clipboard = "unnamedplus"
  vim.opt.scrolloff = 10

  -- Left padding & sign column
  vim.opt.numberwidth = 1
  vim.opt.signcolumn = "yes:2"

  vim.opt.cmdheight = 1
  vim.opt.timeoutlen = 500
  vim.opt.mouse = "nvi"
  vim.opt.backupcopy = "yes"

  -- Treat .env files as shell
  vim.filetype.add {
    pattern = {
      [".*%.env.*"] = "sh",
    },
  }
end

return set_options
