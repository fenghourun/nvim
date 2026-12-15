local logo = [[
                       1
      ψ = 1 + ───────────────────
                         1
              1 + ───────────────
                           1
                  1 + ───────────
                             1
                      1 + ───────
                          1 + ...
]]

local function version_footer()
  local v = vim.version()
  return "  Neovim v" .. v.major .. "." .. v.minor .. "." .. v.patch
end

local PICKER_EXCLUDES = {
  "node_modules",
  "package-lock.json",
  "Cargo.lock",
  "lazy-lock.json",
  ".git",
  "dist",
  ".turbo",
  ".venv",
  "target",
  "data",
}

local OPAQUE_WINHL = table.concat({
  "Normal:SnacksPickerFloat",
  "NormalFloat:SnacksPickerFloat",
  "EndOfBuffer:SnacksPickerFloat",
  "SignColumn:SnacksPickerFloat",
  "FoldColumn:SnacksPickerFloat",
  "LineNr:SnacksPickerFloatMuted",
  "CursorLineNr:SnacksPickerFloat",
  "NonText:SnacksPickerFloatMuted",
  "CursorLine:SnacksPickerFloatSel",
  "Visual:SnacksPickerFloatSel",
  "FloatBorder:SnacksPickerFloatBorder",
  "FloatTitle:SnacksPickerFloatTitle",
  "SnacksPicker:SnacksPickerFloat",
  "SnacksPickerNormal:SnacksPickerFloat",
  "SnacksPickerBorder:SnacksPickerFloatBorder",
  "SnacksPickerTitle:SnacksPickerFloatTitle",
  "SnacksPickerPreview:SnacksPickerFloat",
  "SnacksPickerPreviewBorder:SnacksPickerFloatBorder",
  "SnacksPickerPreviewTitle:SnacksPickerFloatTitle",
  "SnacksPickerPreviewCursorLine:SnacksPickerFloatSel",
  "SnacksPickerList:SnacksPickerFloat",
  "SnacksPickerListBorder:SnacksPickerFloatBorder",
  "SnacksPickerListTitle:SnacksPickerFloatTitle",
  "SnacksPickerListCursorLine:SnacksPickerFloatSel",
  "SnacksPickerInput:SnacksPickerFloat",
  "SnacksPickerInputBorder:SnacksPickerFloatBorder",
  "SnacksPickerInputTitle:SnacksPickerFloatTitle",
}, ",")

-- Invisible 1-cell space border so borderless popups have clean outer padding
-- and uniform background with zero drawn border lines.
local PAD_BORDER = { " ", " ", " ", " ", " ", " ", " ", " " }

---@param picker snacks.Picker
local function apply_opaque_surface(picker)
  if picker.preview then
    picker.preview.winhl = OPAQUE_WINHL
    if picker.preview.win and picker.preview.win.opts and picker.preview.win.opts.wo then
      local wo = picker.preview.win.opts.wo
      ---@cast wo table<string, any>
      wo.winhighlight = OPAQUE_WINHL
    end
  end
  for _, w in pairs(picker.layout.wins or {}) do
    if w and w.win and vim.api.nvim_win_is_valid(w.win) then
      vim.wo[w.win].winhighlight = OPAQUE_WINHL
    end
  end
  for _, w in ipairs(picker.layout.box_wins or {}) do
    if w and w.win and vim.api.nvim_win_is_valid(w.win) then
      vim.wo[w.win].winhighlight = OPAQUE_WINHL
    end
  end
end

local LSP_POPUP_SOURCE = {
  format = "filename",
  layout = {
    preset = function()
      return vim.o.columns >= 140 and "lsp_wide" or "lsp_narrow"
    end,
  },
  on_show = apply_opaque_surface,
  win = {
    input = { wo = { winhighlight = OPAQUE_WINHL } },
    list = { wo = { winhighlight = OPAQUE_WINHL } },
    preview = { wo = { winhighlight = OPAQUE_WINHL } },
  },
}

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    scroll = { enabled = true },
    indent = {
      enabled = true,
      indent = {
        char = "│",
        hl = "SnacksIndent",
      },
      animate = { enabled = false },
      scope = {
        enabled = true,
        char = "│",
        underline = false,
        hl = "SnacksIndentScope",
      },
    },
    dashboard = {
      enabled = true,
      preset = {
        header = logo,
        keys = {
          {
            icon = "  ",
            key = "f",
            desc = "Find File",
            action = function()
              require("snacks").picker.smart()
            end,
          },
          { icon = "  ", key = "p", desc = "Configure plugins", action = ":Lazy" },
          { icon = "  ", key = "l", desc = "Configure lsp", action = ":Mason" },
          { icon = "  ", key = "q", desc = "Quit Neovim", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 2 },
        { text = version_footer(), align = "center", hl = "footer" },
      },
    },
    statuscolumn = {
      enabled = true,
      left = { "mark", "sign" },
      right = { "fold", "git" },
      folds = {
        open = false,
        git_hl = false,
      },
    },
    explorer = {
      replace_netrw = true,
    },
    picker = {
      layouts = {
        lsp_wide = {
          layout = {
            box = "horizontal",
            backdrop = false,
            width = 0.75,
            min_width = 80,
            max_width = 180,
            height = 0.75,
            max_height = 44,
            border = "none",
            {
              box = "vertical",
              border = PAD_BORDER,
              title = "{title} {live} {flags}",
              title_pos = "left",
              { win = "input", height = 1, border = "none" },
              { win = "list", border = "none" },
            },
            {
              win = "preview",
              title = "{preview}",
              title_pos = "left",
              border = PAD_BORDER,
              width = 0.55,
            },
          },
        },
        lsp_narrow = {
          layout = {
            box = "vertical",
            backdrop = false,
            width = 0.85,
            min_width = 70,
            height = 0.8,
            max_height = 44,
            border = PAD_BORDER,
            title = "{title} {live} {flags}",
            title_pos = "left",
            { win = "input", height = 1, border = "none" },
            { win = "list", border = "none" },
            {
              win = "preview",
              title = "{preview}",
              title_pos = "left",
              height = 0.5,
              border = "none",
            },
          },
        },
      },
      -- Ultrawide-friendly default layout for all preview pickers (grep, LSP usages, defs, etc.)
      layout = {
        preset = function()
          return vim.o.columns >= 140 and "default" or "vertical"
        end,
        layout = {
          backdrop = false,
          width = 0.75,
          min_width = 80,
          max_width = 180,
          height = 0.75,
          max_height = 44,
        },
      },
      sources = {
        smart = {
          multi = { "buffers", "git_status", "recent", "files" },
          filter = { cwd = true },
          layout = {
            preset = "select",
            layout = {
              backdrop = false,
              width = 0.45,
              min_width = 70,
              max_width = 110,
              height = 0.55,
              min_height = 15,
              max_height = 34,
            },
          },
        },
        files = {
          hidden = true,
          exclude = PICKER_EXCLUDES,
          layout = {
            preset = "select",
            layout = {
              backdrop = false,
              width = 0.45,
              min_width = 70,
              max_width = 110,
              height = 0.55,
              min_height = 15,
              max_height = 34,
            },
          },
        },
        grep = {
          hidden = true,
          exclude = PICKER_EXCLUDES,
        },
        lsp_references = LSP_POPUP_SOURCE,
        lsp_definitions = LSP_POPUP_SOURCE,
        explorer = {
          ignored = false,
          hidden = true,
          git_status = true,
          git_status_open = true,
          format = function(item, picker)
            return require("util.explorer_counts").format(item, picker)
          end,
          layout = { layout = { position = "bottom" } },
        },
      },
    },
  },
}
