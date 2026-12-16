local get_colors = require "theme.colors"

-- Filetypes that should never show a winbar
local excluded_filetypes = {
  snacks_dashboard = true,
  snacks_picker_list = true,
  snacks_picker_input = true,
  snacks_explorer = true,
  help = true,
  qf = true,
  trouble = true,
  ["which-key"] = true,
}

-- Whether the current window should display the file-path winbar
local function should_show_winbar()
  local win = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return false
  end

  local buf = vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].buftype ~= "" then
    return false
  end
  if excluded_filetypes[vim.bo[buf].filetype] then
    return false
  end
  return vim.api.nvim_buf_get_name(buf) ~= ""
end

---@type table<string, string>
local winbar_prefix_cache = {}

-- Renders " <icon> repo / path/to/filename ●" (repo-relative inside git repos,
-- ~-collapsed otherwise) using statusline highlight syntax.
function _G.render_winbar()
  local buf = vim.api.nvim_get_current_buf()
  local filepath = vim.api.nvim_buf_get_name(buf)
  if filepath == "" then
    return ""
  end

  local prefix = winbar_prefix_cache[filepath]
  if not prefix then
    local root = vim.fs.root(buf, ".git")
    local repo_part = ""
    local display
    if root and filepath:sub(1, #root + 1) == root .. "/" then
      repo_part = "%#WinBarRepo#" .. vim.fs.basename(root) .. "%#WinBarPath# / "
      display = filepath:sub(#root + 2)
    else
      display = vim.fn.fnamemodify(filepath, ":~")
    end

    local dir = vim.fn.fnamemodify(display, ":h")
    dir = (dir == "." or dir == "") and "" or (dir .. "/")
    local name = vim.fn.fnamemodify(display, ":t")

    local icon, icon_hl = "", "WinBarFileName"
    local ok, mini_icons = pcall(require, "mini.icons")
    if ok then
      local i, hl = mini_icons.get("file", name)
      if i and i ~= "" then
        icon, icon_hl = i, hl
      end
    end

    prefix = table.concat {
      " ",
      "%#",
      icon_hl,
      "#",
      icon,
      " ",
      repo_part,
      "%#WinBarPath#",
      dir,
      "%#WinBarFileName#",
      name,
    }
    if ok then
      winbar_prefix_cache[filepath] = prefix
    end
  end

  local modified = vim.bo[buf].modified and "  %#WinBarModified#●" or ""
  return prefix .. modified
end

local winbar_group = vim.api.nvim_create_augroup("CustomWinBar", { clear = true })

return function()
  local colors = get_colors()

  vim.api.nvim_set_hl(0, "WinBar", { fg = colors.text_primary, bg = "none" })
  vim.api.nvim_set_hl(0, "WinBarNC", { fg = colors.grey, bg = "none" })
  vim.api.nvim_set_hl(0, "WinBarRepo", { fg = colors.func, bg = "none" })
  vim.api.nvim_set_hl(0, "WinBarPath", { fg = colors.grey, bg = "none" })
  vim.api.nvim_set_hl(0, "WinBarFileName", { fg = colors.text_primary, bg = "none", bold = true })
  vim.api.nvim_set_hl(0, "WinBarModified", { fg = colors.orange, bg = "none" })

  local function update_winbar()
    vim.wo.winbar = should_show_winbar() and "%{%v:lua.render_winbar()%}" or ""
  end

  vim.api.nvim_clear_autocmds { group = winbar_group }
  vim.api.nvim_create_autocmd(
    { "BufWinEnter", "WinEnter", "BufEnter", "FileType", "BufWritePost" },
    {
      group = winbar_group,
      callback = update_winbar,
    }
  )

  update_winbar()
end
