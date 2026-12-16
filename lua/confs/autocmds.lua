local function set_autocmds()
  -- Trigger autoread silently when returning to a buffer or pane edited on disk
  vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
    group = vim.api.nvim_create_augroup("AutoChecktime", { clear = true }),
    callback = function()
      if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then
        pcall(vim.cmd, "checktime")
      end
    end,
  })

  -- Don't continue comments on next line after enter
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function()
      vim.opt_local.formatoptions:remove { "c", "r", "o" }
    end,
  })

  -- Set syntax to shell for envrc
  vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
    pattern = "*.envrc",
    callback = function()
      vim.bo.syntax = "sh"
    end,
  })

  vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
      vim.hl.on_yank {
        higroup = "Visual",
        timeout = 300,
      }
    end,
  })

  -- LSP attach hooks
  local format_group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true })
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not client then
        return
      end

      -- Native 0.12 LSP completion (on-demand via <C-Space> / <C-x><C-o>)
      if client:supports_method "textDocument/completion" then
        vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = false })
      end

      -- Biome owns formatting for JSON/JS/TS. jsonls and ts_ls also advertise
      -- textDocument/formatting, and vim.lsp.buf.format runs every capable
      -- client, so leaving them on means two formatters fight over the buffer
      -- and whichever applies last wins. Keep them for diagnostics, schema
      -- validation and completion; drop their formatting.
      if client.name == "jsonls" or client.name == "ts_ls" then
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
      end

      if client:supports_method "textDocument/formatting" then
        -- Clear any existing hook for this buffer first so multiple LSP clients
        -- attaching (e.g. ts_ls + biome) don't stack and format the buffer twice.
        vim.api.nvim_clear_autocmds { group = format_group, buffer = args.buf }
        vim.api.nvim_create_autocmd("BufWritePre", {
          group = format_group,
          buffer = args.buf,
          callback = function()
            vim.lsp.buf.format { bufnr = args.buf, async = false }
          end,
        })
      end

      -- Enable inlay hints for Rust and Lean (toggle anytime with <leader>th)
      if
        (client.name == "rust_analyzer" or client.name == "leanls")
        and client:supports_method "textDocument/inlayHint"
      then
        vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
      end
    end,
  })
end

return set_autocmds
