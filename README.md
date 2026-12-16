# Neovim Configuration

Fast, minimal Neovim (>= v0.12) configuration tuned for code comprehension,
navigation, and surgical editing inside Kitty and tmux.

## Requirements

- Neovim >= v0.12.0
- `fd`, `ripgrep`, `tree-sitter`, `node`
- A Nerd Font (e.g. `font-jetbrains-mono-nerd-font`)

```sh
brew install neovim fd ripgrep tree-sitter node
brew install --cask font-jetbrains-mono-nerd-font
```

## Architecture

- `init.lua` — enables `vim.loader` bytecode cache, disables unused remote providers, loads core modules and `lazy.nvim`
- `lua/options.lua` — editor defaults, Tree-sitter AST folding (`customFoldText`), `autoread`, native 0.12 LSP completion
- `lua/confs/` — `autocmds.lua` (silent `checktime`, LSP attach, format-on-save), `keymaps.lua`, `commands.lua` (`:ReloadConfig`)
- `lua/util/` — `explorer_counts.lua` (cached file line counts & async `.gitignore`-aware folder rollups), `lsp.lua` (bidirectional `<C-d>`)
- `lua/plugins/` — declarative `lazy.nvim` specs (`snacks.nvim`, `nvim-treesitter`, `mason-org/mason*`, `trouble.nvim`, `gitsigns.nvim`, `barbar.nvim`, `noice.nvim`, `lualine.nvim`, `lean.nvim`)
- `lua/theme/` — custom transparent `chalk` theme harmonized with Kitty/tmux (`#182b26` base, `#1e362f` active surfaces, `#213b33` opaque foreground popups)

## Core Keymaps (`<Space>` leader)

- `<C-p>` — smart file finder (open buffers, git-modified, recent, repo files)
- `<C-f>` — live grep (ultrawide side-by-side preview; vertical in narrow splits)
- `<leader>e` — bottom file explorer with aligned file & folder line counts
- `<C-d>` — go to definition (or open usages when already on the definition)
- `grr` — go to usages/references (opaque borderless foreground popup)
- `<C-h>` — hover docs; `<C-j>` / `<C-k>` — next/prev diagnostic
- `<C-Space>` (insert) — on-demand native LSP completion
- `<leader>th` — toggle inlay hints (on by default for Rust & Lean)
- `<leader>cs` / `<leader>cl` / `<leader>xx` — Trouble symbols, LSP, diagnostics
- `<leader>1`–`<leader>9`, `H` / `L`, `<leader>w` — buffer tabs (`barbar.nvim`)

## Checks

Run format, LuaLS static type-checking, headless smoke tests, and startup
latency gate (also wired into `.git/hooks/pre-commit`):

```sh
./scripts/check.sh
```

## Lean

`lean.nvim` lazy-loads on `.lean` files and bootstraps `elan` automatically if
missing (`:Lazy build lean.nvim` to trigger manually).
