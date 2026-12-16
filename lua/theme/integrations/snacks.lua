local get_colors = require "theme.colors"

return function()
  local colors = get_colors()
  -- Everything in the snacks picker/explorer/dashboard is kept transparent.
  -- Always pair `bg = "none"` with an explicit `fg` so snacks' `default = true`
  -- highlight links never clobber the group when lazy-loaded.
  vim.api.nvim_set_hl(0, "SnacksPicker", { bg = "none", fg = colors.text_primary })
  vim.api.nvim_set_hl(0, "SnacksNormal", { bg = "none", fg = colors.text_primary })
  vim.api.nvim_set_hl(0, "SnacksNormalNC", { bg = "none", fg = colors.text_primary })
  vim.api.nvim_set_hl(0, "SnacksFooter", { bg = "none", fg = colors.text_primary })
  vim.api.nvim_set_hl(0, "SnacksList", { bg = "none", fg = colors.text_primary })
  vim.api.nvim_set_hl(0, "SnacksPickerTree", { fg = colors.line })
  vim.api.nvim_set_hl(0, "SnacksPickerTitle", { fg = colors.red, bg = "none" })
  vim.api.nvim_set_hl(0, "SnacksPickerBorder", { fg = colors.background_dark, bg = "none" })

  -- Opaque borderless foreground surface for LSP popups (grr / <C-d> usages & definitions)
  vim.api.nvim_set_hl(0, "SnacksPickerFloat", { fg = colors.text_primary, bg = colors.float_bg })
  vim.api.nvim_set_hl(0, "SnacksPickerFloatBorder", { fg = colors.float_bg, bg = colors.float_bg })
  vim.api.nvim_set_hl(0, "SnacksPickerFloatTitle", { fg = colors.red, bg = colors.float_bg })
  vim.api.nvim_set_hl(0, "SnacksPickerFloatMuted", { fg = colors.grey, bg = colors.float_bg })
  vim.api.nvim_set_hl(0, "SnacksPickerFloatSel", { bg = colors.float_sel })

  vim.api.nvim_set_hl(0, "SnacksPickerToggle", { bg = "none", fg = colors.text_primary })
  vim.api.nvim_set_hl(
    0,
    "SnacksPickerToggleHidden",
    { fg = colors.background_dark, bg = colors.cyan }
  )
  vim.api.nvim_set_hl(
    0,
    "SnacksPickerToggleIgnored",
    { fg = colors.background_dark, bg = colors.yellow }
  )

  -- Dashboard (matches original alpha look)
  vim.api.nvim_set_hl(0, "SnacksDashboardNormal", { fg = colors.text_primary, bg = "none" })
  vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = colors.red, bg = "none" })
  vim.api.nvim_set_hl(0, "SnacksDashboardDesc", { fg = colors.red, bg = "none" })
  vim.api.nvim_set_hl(0, "SnacksDashboardIcon", { fg = colors.red, bg = "none" })
  vim.api.nvim_set_hl(0, "SnacksDashboardKey", { fg = colors.red, bg = "none" })
  vim.api.nvim_set_hl(0, "SnacksDashboardFooter", { fg = colors.dark_purple, bg = "none" })

  -- Indent guides & active scope (matches original ibl look)
  vim.api.nvim_set_hl(0, "SnacksIndent", { fg = colors.ibl_line })
  vim.api.nvim_set_hl(0, "SnacksIndentScope", { fg = colors.ibl_scope })
end
