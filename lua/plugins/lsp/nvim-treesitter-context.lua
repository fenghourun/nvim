return {
  "nvim-treesitter/nvim-treesitter-context",
  event = "VeryLazy",
  opts = {
    enable = true,
    max_lines = 4,
    trim_scope = "outer",
    min_window_height = 0,
    zindex = 20,
    mode = "cursor",
    separator = nil,
  },
}
