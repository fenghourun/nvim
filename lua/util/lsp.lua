-- LSP navigation helpers.

local M = {}

---@class LspRangePos
---@field line integer
---@field character integer

---@class LspRange
---@field start LspRangePos
---@field ["end"] LspRangePos

---@class ResolvedLocation
---@field raw table
---@field uri string
---@field range LspRange
---@field enc string

---@param path string
---@return string
local function canonical_path(path)
  return vim.fs.normalize(vim.uv.fs_realpath(path) or path)
end

-- Smart <C-d>: jump to definition from a callsite; when already on the
-- definition itself, open references/callers in the picker instead.
function M.smart_definition()
  local buf = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients { bufnr = buf, method = "textDocument/definition" }
  if #clients == 0 then
    vim.notify("No LSP client with definition support attached", vim.log.levels.INFO)
    return
  end

  local cur_path = canonical_path(vim.api.nvim_buf_get_name(buf))
  local cur_line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local encoding = clients[1].offset_encoding or "utf-16"
  local params = vim.lsp.util.make_position_params(0, encoding)

  vim.lsp.buf_request_all(buf, "textDocument/definition", params, function(results)
    ---@type ResolvedLocation[]
    local locations = {}
    ---@type table<string, boolean>
    local seen = {}

    for client_id, resp in pairs(results) do
      local res = resp and resp.result
      if res then
        local list = vim.islist(res) and res or { res }
        local client = vim.lsp.get_client_by_id(client_id)
        local enc = (client and client.offset_encoding) or encoding
        for _, loc in ipairs(list) do
          local uri = loc.targetUri or loc.uri
          local range = loc.targetSelectionRange or loc.targetRange or loc.range
          if uri and range then
            local key = string.format("%s:%d:%d", uri, range.start.line, range.start.character)
            if not seen[key] then
              seen[key] = true
              table.insert(locations, { raw = loc, uri = uri, range = range, enc = enc })
            end
          end
        end
      end
    end

    if #locations == 0 then
      require("snacks").picker.lsp_references()
      return
    end

    if #locations == 1 then
      local loc = locations[1]
      local loc_path = canonical_path(vim.uri_to_fname(loc.uri))
      local on_def = loc_path == cur_path
        and cur_line >= loc.range.start.line
        and cur_line <= loc.range["end"].line
      if on_def then
        require("snacks").picker.lsp_references()
      else
        vim.cmd "normal! m'"
        vim.lsp.util.show_document(loc.raw, loc.enc, { focus = true })
      end
      return
    end

    require("snacks").picker.lsp_definitions()
  end)
end

return M
