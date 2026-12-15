return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require "nvim-treesitter"
    -- The main branch installs both parsers and queries here. Registering the
    -- directory puts matching parser/query pairs ahead of any legacy files.
    ts.setup {
      install_dir = vim.fn.stdpath "data" .. "/site",
    }

    -- Neovim 0.12 ships parsers (lua, vim, ...) that match its bundled queries.
    -- Prefer them over stale nvim-treesitter parser builds that can shadow them
    -- and cause "Invalid node type" query errors.
    for _, lang in ipairs { "lua", "vim" } do
      for _, parser in ipairs(vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", true)) do
        if not parser:find("/nvim%-treesitter/", 1, false) then
          vim.treesitter.language.add(lang, { path = parser })
          break
        end
      end
    end

    local ensure_installed = {
      "bash",
      "luadoc",
      "python",
      "typescript",
      "javascript",
      "jsdoc",
      "json",
      "rust",
      "gitcommit",
      "gitignore",
      "git_rebase",
      "git_config",
      "tsx",
      "markdown",
      "markdown_inline",
      "vim",
      "vimdoc",
      "regex",
    }

    vim.api.nvim_create_user_command("TSInstallConfigured", function()
      ts.install(ensure_installed, { max_jobs = 1 })
    end, { desc = "Install this config's Tree-sitter parsers" })

    -- Enable highlighting + indentation wherever a parser is available
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev)
        local ft = vim.bo[ev.buf].filetype
        if ft == "latex" then
          return
        end
        local lang = vim.treesitter.language.get_lang(ft) or ft
        if not pcall(vim.treesitter.start, ev.buf, lang) then
          return
        end
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        -- Use AST folding where a Tree-sitter parser is active so files can be
        -- collapsed cleanly to their struct/trait/fn skeleton (<leader>zo).
        for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
          vim.wo[win].foldmethod = "expr"
          vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        end
      end,
    })
  end,
}
