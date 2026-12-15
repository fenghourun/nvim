local base_colors = {
  black = "#616161",
  blue = "#afd4fa",
  cyan = "#d0d1fa",
  green = "#c3f884",
  magenta = "#f295f7",
  red = "#f08978",
  light_white = "#ffffff",
  white = "#f1f1f1",
  yellow = "#fefdc8",
  background_light = "#1e362f",
  background = "#1c1f20",
  background1 = "#23262a",
  background2 = "#2b2f33",
  background_dark = "#182b26",
  selection = "#29302b",
  grey = "#a1aab4",
  line = "#504f4f",
  dark_green = "#003748",
  orange = "#f34b00",
  dark_blue = "#178ec8",
  dark_purple = "#c678dd",
  pink = "#d3859b",
}

local M = {
  -- Base Colors
  black = base_colors.black,
  -- Transparent ("none") so the terminal's background opacity shows through.
  background = "none",
  background1 = base_colors.background1,
  background2 = base_colors.background2,
  background_dark = base_colors.background_dark,
  background_light = base_colors.background_light,
  selection = base_colors.selection,
  blue = base_colors.blue,
  cyan = base_colors.cyan,
  green = base_colors.green,
  purple = base_colors.magenta,
  red = base_colors.red,
  light_white = base_colors.light_white,
  white = base_colors.white,
  grey = base_colors.grey,
  line = base_colors.line,
  dark_green = base_colors.dark_green,
  orange = base_colors.orange,
  dark_blue = base_colors.dark_blue,
  dark_purple = base_colors.dark_purple,
  yellow = base_colors.yellow,
  pink = base_colors.pink,

  -- Text & UI
  text_primary = base_colors.white,
  text_highlight = base_colors.yellow,
  line_nr = base_colors.line,
  pmenu_bg = base_colors.background_light,
  pmenu_sel_bg = base_colors.selection,
  cursor_line_background = base_colors.background_light,
  which_key_background = base_colors.background_dark,
  noice_background = base_colors.background_light,
  -- Foreground popup ramp matching Kitty's #182b26 → #1e362f muted dark-green hue (162°, ~28% sat)
  float_bg = "#213b33",
  float_sel = "#2a4b41",
  ibl_line = "#2f302e",
  ibl_scope = base_colors.red,
  scrollview = "#3b3937",
  search = "#393527",

  -- Barbar
  barbar_background = "none",
  barbar_background_inactive = base_colors.background_light,
  barbar_background_current = base_colors.background,
  barbar_current_index = base_colors.background,
  barbar_inactive_index = base_colors.background_light,

  -- GitSigns
  git_signs_add = "#487e02",
  git_signs_blame = base_colors.line,

  -- Lualine
  lualine_background = base_colors.background_dark,
  lualine_background_dark = "#2a75a6",
  lualine_mode_background = base_colors.background_dark,
  lualine_normal_foreground = base_colors.red,
  lualine_insert_foreground = base_colors.green,
  lualine_lsp_foreground = base_colors.blue,
  lualine_progress_foreground = base_colors.red,
  lualine_location_foreground = base_colors.red,
  lualine_filetype_foreground = base_colors.blue,
  lualine_diff_add = base_colors.green,
  lualine_diff_change = base_colors.yellow,
  lualine_diff_delete = base_colors.red,
  lualine_branch = base_colors.magenta,

  -- Diagnostics
  diagnostics_error = "#f14c4c",
  diagnostic_unnecessary = "#a79d82",

  -- Subtle green-tinted fill for the treesitter-context outer-scope banner
  context_background = "#26302a",

  -- Syntax highlighting
  keyword = "#fe8018",
  keyword_import_typescript = "#fb4834",
  keyword_coroutine_typescript = "#fb4834",
  type = "#fabd2f",
  variable = "#83a598",
  variable_member = "#83a598",
  property = "#83a598",
  string = "#b8bb26",
  func = "#8ec07c",
  operator = "#fe8019",
  bracket = "#b16286",
  special = base_colors.pink,
  delimiter = "#8ec07c",
  match_paren_background = "#5e564e",
  variable_builtin = base_colors.pink,
  constant = base_colors.pink,
  comment = "#8f8476",
}

return M
