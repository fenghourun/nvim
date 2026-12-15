-- Cached file line counts + async .gitignore-aware folder rollups for the
-- snacks explorer, rendered in a fixed vertical column beside the tree.

local M = {}

---@class ExplorerFileCount
---@field size integer
---@field sec integer
---@field nsec integer
---@field label? string
---@field hl? string

---@class ExplorerDirRollup
---@field ts integer
---@field dirs table<string, integer>

---@type table<string, ExplorerFileCount>
local file_cache = {}
---@type table<string, ExplorerDirRollup>
local dir_cache = {}
---@type table<string, boolean>
local dir_inflight = {}

local MAX_COUNT_BYTES = 2 * 1024 * 1024
local DIR_TTL_MS = 30000
local COUNT_COL = 46

---@param n integer
---@return string
function M.fmt_compact_lines(n)
  if n >= 1000000 then
    return string.format("%.1fM L", n / 1000000)
  elseif n >= 100000 then
    return string.format("%.0fk L", n / 1000)
  elseif n >= 1000 then
    return string.format("%.1fk L", n / 1000)
  end
  return n .. " L"
end

---@param path string
---@return string?, string?
function M.format_file_count(path)
  local stat = vim.uv.fs_stat(path)
  if not stat or stat.type ~= "file" then
    return nil, nil
  end
  local mtime = stat.mtime or { sec = 0, nsec = 0 }
  local cached = file_cache[path]
  if
    cached
    and cached.size == stat.size
    and cached.sec == mtime.sec
    and cached.nsec == mtime.nsec
  then
    return cached.label, cached.hl
  end

  local label, hl
  if stat.size == 0 then
    label, hl = "0 L", "Comment"
  elseif stat.size > MAX_COUNT_BYTES then
    label, hl = string.format("%.1fMB", stat.size / (1024 * 1024)), "Comment"
  else
    local fd = vim.uv.fs_open(path, "r", 438)
    if fd then
      local data = vim.uv.fs_read(fd, stat.size, 0)
      vim.uv.fs_close(fd)
      if data then
        if data:sub(1, 1024):find("\0", 1, true) then
          label, hl = string.format("%.0fKB", math.max(1, stat.size / 1024)), "Comment"
        else
          local _, newlines = data:gsub("\n", "")
          local lines = newlines + (data:sub(-1) == "\n" and 0 or 1)
          label = M.fmt_compact_lines(lines)
          if lines >= 800 then
            hl = "SnacksPickerTitle"
          elseif lines >= 300 then
            hl = "DiagnosticWarn"
          else
            hl = "Comment"
          end
        end
      end
    end
  end

  file_cache[path] = {
    size = stat.size,
    sec = mtime.sec,
    nsec = mtime.nsec,
    label = label,
    hl = hl,
  }
  return label, hl
end

---@param root string
---@param picker snacks.Picker
---@return table<string, integer>?
local function ensure_dir_rollups(root, picker)
  local now = vim.uv.now()
  local entry = dir_cache[root]
  if entry and (now - entry.ts) < DIR_TTL_MS then
    return entry.dirs
  end
  if not dir_inflight[root] then
    dir_inflight[root] = true
    vim.system({ "rg", "-c", "^", "--no-messages", "." }, { cwd = root, text = true }, function(res)
      dir_inflight[root] = nil
      if res.code ~= 0 or not res.stdout then
        return
      end
      ---@type table<string, integer>
      local dirs = {}
      for line in res.stdout:gmatch "[^\r\n]+" do
        local rel, cnt = line:match "^(.*):(%d+)$"
        local n = tonumber(cnt)
        if rel and n then
          rel = rel:gsub("^%./", "")
          local full = root .. "/" .. rel
          local dir = vim.fs.dirname(full)
          while dir and #dir >= #root do
            dirs[dir] = (dirs[dir] or 0) + n
            if dir == root then
              break
            end
            local parent = vim.fs.dirname(dir)
            if parent == dir then
              break
            end
            dir = parent
          end
        end
      end
      dir_cache[root] = { ts = vim.uv.now(), dirs = dirs }
      vim.schedule(function()
        if picker and not picker.closed and picker.list then
          picker.list:render()
        end
      end)
    end)
  end
  return entry and entry.dirs or nil
end

---@param path string
---@param picker snacks.Picker
---@return string?, string?
function M.format_dir_count(path, picker)
  local root = vim.fs.normalize(picker:cwd())
  local norm = vim.fs.normalize(path):gsub("/+$", "")
  local dirs = ensure_dir_rollups(root, picker)
  if not dirs then
    return nil, nil
  end
  local total = dirs[norm]
  if not total then
    return nil, nil
  end
  local hl = total >= 25000 and "DiagnosticWarn" or "Comment"
  return M.fmt_compact_lines(total), hl
end

---@param parts snacks.picker.Highlight[]
---@return integer
local function row_display_width(parts)
  local width = 0
  for _, seg in ipairs(parts) do
    if type(seg[1]) == "string" then
      width = width + vim.fn.strdisplaywidth(seg[1])
    end
  end
  return width
end

---@param item snacks.picker.Item
---@param picker snacks.Picker
---@return snacks.picker.Highlight[]
function M.format(item, picker)
  local ret = require("snacks.picker.format").file(item, picker)
  if item.file then
    local path = require("snacks.picker.util").path(item) or item.file
    if path then
      local label, hl
      if item.dir then
        label, hl = M.format_dir_count(path, picker)
      else
        label, hl = M.format_file_count(path)
      end
      if label then
        local pad = math.max(2, COUNT_COL - row_display_width(ret))
        ret[#ret + 1] = {
          string.rep(" ", pad) .. string.format("%8s", label),
          hl,
          virtual = true,
        }
      end
    end
  end
  return ret
end

vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("ExplorerLineCountInvalidate", { clear = true }),
  callback = function()
    dir_cache = {}
  end,
})

return M
