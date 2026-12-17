#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MASON_BIN="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin"
LAZY_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy"
MAX_STARTUP_MS="${NVIM_MAX_STARTUP_MS:-200}"

find_bin() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    command -v "$name"
  elif [[ -x "$MASON_BIN/$name" ]]; then
    echo "$MASON_BIN/$name"
  else
    return 1
  fi
}

echo "==> 1/4 Format check (stylua)"
STYLUA="$(find_bin stylua)" || { echo "FAIL: stylua not found (install via :MasonInstall stylua)" >&2; exit 1; }
"$STYLUA" --check --config-path "$ROOT/.stylua.toml" "$ROOT/init.lua" "$ROOT/lua"
echo "    OK"

echo "==> 2/4 Static & type check (lua-language-server)"
LUALS="$(find_bin lua-language-server)" || { echo "FAIL: lua-language-server not found" >&2; exit 1; }
VIMRUNTIME_DIR="$(nvim --headless -c 'io.write(vim.env.VIMRUNTIME)' +qa 2>/dev/null)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

python3 - "$ROOT/.luarc.json" "$TMP_DIR/luarc.json" "$VIMRUNTIME_DIR" "$LAZY_DIR" <<'PY'
import json, os, sys
src, dst, vimrt, lazy = sys.argv[1:5]
with open(src) as f:
    cfg = json.load(f)
libs = [os.path.join(vimrt, "lua"), "${3rd}/luv/library"]
for plug in ("snacks.nvim", "lazy.nvim", "gitsigns.nvim", "lean.nvim"):
    p = os.path.join(lazy, plug, "lua")
    if os.path.isdir(p):
        libs.append(p)
cfg.setdefault("workspace", {})["library"] = libs
with open(dst, "w") as f:
    json.dump(cfg, f, indent=2)
PY

"$LUALS" --check "$ROOT" \
  --configpath "$TMP_DIR/luarc.json" \
  --checklevel=Warning \
  --check_out_path="$TMP_DIR/check.json" \
  --logpath="$TMP_DIR/luals-log" >/dev/null 2>&1 || true

python3 - "$TMP_DIR/check.json" <<'PY'
import json, sys
path = sys.argv[1]
try:
    with open(path) as f:
        data = json.load(f)
except FileNotFoundError:
    print("FAIL: lua-language-server produced no check output", file=sys.stderr)
    sys.exit(1)

if not data:
    print("    OK (0 diagnostics)")
    sys.exit(0)

count = 0
for uri, diags in sorted(data.items()):
    rel = uri.replace("file://", "")
    for d in diags:
        count += 1
        line = d["range"]["start"]["line"] + 1
        col = d["range"]["start"]["character"] + 1
        code = d.get("code", "")
        msg = d.get("message", "").replace("\n", " ")
        print(f"    {rel}:{line}:{col} [{code}] {msg}", file=sys.stderr)

print(f"FAIL: {count} LuaLS diagnostic(s)", file=sys.stderr)
sys.exit(1)
PY

echo "==> 3/4 Headless smoke & unit tests"
nvim --headless \
  -c 'lua
    local function fail(msg)
      io.stderr:write("FAIL: " .. msg .. "\n")
      vim.cmd("cq 1")
    end

    if vim.v.errmsg ~= "" then
      fail("startup v:errmsg = " .. vim.v.errmsg)
    end

    -- Load all VeryLazy UI/LSP plugins and confirm zero errors
    require("lazy").load({
      plugins = {
        "mini.nvim",
        "barbar.nvim",
        "noice.nvim",
        "lualine.nvim",
        "gitsigns.nvim",
        "which-key.nvim",
        "nvim-scrollview",
        "nvim-colorizer.lua",
        "nvim-treesitter-context",
        "ts-comments.nvim",
        "mason-lspconfig.nvim",
      },
    })

    -- Unit-test explorer_counts formatting, test detection, and age formatting
    local ec = require("util.explorer_counts")
    assert(ec.fmt_compact_lines(0) == "0 L", "0 L")
    assert(ec.fmt_compact_lines(42) == "42 L", "42 L")
    assert(ec.fmt_compact_lines(1044) == "1.0k L", "1.0k L")
    assert(ec.fmt_compact_lines(45300) == "45.3k L", "45.3k L")
    assert(ec.fmt_compact_lines(1350000) == "1.4M L", "1.4M L")
    assert(ec.is_test_path("/repo/crates/foo/tests/bar.rs") == true, "tests dir")
    assert(ec.is_test_path("/repo/crates/foo/src/risk_tests.rs") == true, "_tests.rs")
    assert(ec.is_test_path("/repo/crates/foo/src/runner.rs") == false, "prod rs")
    assert(ec.is_test_path("/repo/crates/foo/src/kani_proofs.rs") == false, "kani proofs stay bright")
    assert(ec.fmt_age(30) == "now", "now")
    assert(ec.fmt_age(7200) == "2h", "2h")
    assert(ec.fmt_age(86400 * 3) == "3d", "3d")
    assert(ec.fmt_age(86400 * 21) == "3w", "3w")

    -- Verify every configured LSP server exists in nvim-lspconfig and is not deprecated
    local lsp_specs = require("plugins.lsp.init")
    for _, spec in ipairs(lsp_specs) do
      if type(spec) == "table" and spec[1] == "mason-org/mason-lspconfig.nvim" then
        for _, server in ipairs(spec.opts.ensure_installed or {}) do
          local files = vim.api.nvim_get_runtime_file("lsp/" .. server .. ".lua", false)
          if #files == 0 then
            fail("LSP server not found in runtimepath: " .. server)
          end
          local src = table.concat(vim.fn.readfile(files[1]), "\n")
          if src:find("vim%.deprecate") or src:lower():find("is deprecated") then
            fail("LSP server is deprecated in nvim-lspconfig: " .. server)
          end
        end
      end
    end

    -- Open representative files across filetypes (self-contained temp fixtures)
    local root = vim.fn.stdpath("config")
    local tmp = vim.fn.tempname()
    vim.fn.mkdir(tmp, "p")
    local fixtures = {
      { path = root .. "/init.lua", ts = true },
      { path = tmp .. "/sample.rs", content = { "pub fn add(a: i32, b: i32) -> i32 {", "  a + b", "}" }, ts = true },
      { path = tmp .. "/sample.py", content = { "def add(a: int, b: int) -> int:", "    return a + b" }, ts = true },
      { path = tmp .. "/sample.lean", content = { "theorem trivial_eq : 1 = 1 := rfl" }, ts = false },
    }
    for _, fx in ipairs(fixtures) do
      if fx.content then
        vim.fn.writefile(fx.content, fx.path)
      end
      vim.cmd("edit " .. vim.fn.fnameescape(fx.path))
      if fx.ts and vim.wo.foldmethod ~= "expr" then
        fail("expected TS AST folding on " .. fx.path .. ", got " .. vim.wo.foldmethod)
      end
    end
    vim.fn.delete(tmp, "rf")

    if vim.v.errmsg ~= "" then
      fail("post-smoke v:errmsg = " .. vim.v.errmsg)
    end
  ' +qa
echo "    OK"

echo "==> 4/4 Startup latency budget (<= ${MAX_STARTUP_MS} ms, best of 3)"
# Warm vim.loader cache once, then take best of 3 runs to filter background CPU preemption
nvim --headless +qa
SAMPLES=()
for _ in 1 2 3; do
  rm -f "$TMP_DIR/startup.log"
  nvim --headless --startuptime "$TMP_DIR/startup.log" +qa
  SAMPLES+=("$(awk '/--- NVIM STARTED ---/ { print $1 }' "$TMP_DIR/startup.log" | tail -n 1)")
done
python3 - "$MAX_STARTUP_MS" "${SAMPLES[@]}" <<'PY'
import sys
budget = float(sys.argv[1])
vals = [float(x) for x in sys.argv[2:]]
best = min(vals)
if best > budget:
    print(f"FAIL: best startup {best:.1f} ms (samples: {vals}) exceeds budget {budget:.0f} ms", file=sys.stderr)
    sys.exit(1)
print(f"    OK (best {best:.1f} ms <= {budget:.0f} ms; samples: {[round(v, 1) for v in vals]})")
PY

echo "ALL CHECKS PASSED"
