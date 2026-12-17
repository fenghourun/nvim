return {
  "mason-org/mason.nvim",
  cmd = "Mason",
  build = ":MasonUpdate",
  -- Append Mason to PATH so repo/toolchain LSPs (rustup, elan, .venv,
  -- node_modules) always take priority and Mason only acts as a fallback.
  opts = {
    PATH = "append",
  },
}
