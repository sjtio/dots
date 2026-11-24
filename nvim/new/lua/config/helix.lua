-- Helpers for Helix commands that have no direct Neovim/mini.nvim equivalent.
local M = {}

--- Workspace root: nearest git repo, else the cwd.
function M.root()
  return vim.fs.root(0, '.git') or vim.fn.getcwd()
end

--- Space-g: files with uncommitted changes.
function M.changed_files()
  local root = vim.fs.root(0, '.git')
  if root == nil then return vim.notify('Not in a git repository', vim.log.levels.WARN) end

  local out = vim.system({ 'git', 'status', '--porcelain', '-z', '-uall', '--no-renames' }, { cwd = root, text = true }):wait()
  local items = {}
  for entry in vim.gsplit(out.stdout or '', '\0', { trimempty = true }) do
    local status, path = entry:sub(1, 2), entry:sub(4)
    if not status:find('D') then
      table.insert(items, { text = status .. ' ' .. path, path = vim.fs.joinpath(root, path) })
    end
  end
  if #items == 0 then return vim.notify('No changed files') end

  MiniPick.start({ source = { name = 'Changed files', items = items, cwd = root } })
end

--- LSP goto (gd, gy, gr, ...): jump straight to a single result, otherwise
--- open a picker over all of them.
---@param method 'definition'|'declaration'|'type_definition'|'implementation'|'references'
function M.lsp_goto(method)
  return function()
    local on_list = function(t)
      local items = t.items
      if #items == 0 then return vim.notify('No ' .. method .. ' found') end

      if #items == 1 then
        local item = items[1]
        vim.cmd("normal! m'")
        local buf = item.bufnr or vim.fn.bufadd(item.filename)
        vim.bo[buf].buflisted = true
        vim.api.nvim_win_set_buf(0, buf)
        vim.api.nvim_win_set_cursor(0, { item.lnum, item.col - 1 })
        vim.cmd('normal! zv')
        return
      end

      for _, item in ipairs(items) do
        item.path = item.filename
        local name = vim.fn.fnamemodify(item.filename, ':~:.')
        item.text = ('%s:%d:%d %s'):format(name, item.lnum, item.col, vim.trim(item.text or ''))
      end
      MiniPick.start({ source = { name = 'LSP ' .. method, items = items } })
    end

    if method == 'references' then
      vim.lsp.buf.references({ includeDeclaration = true }, { on_list = on_list })
    else
      vim.lsp.buf[method]({ on_list = on_list })
    end
  end
end

--- Space-h: put a cursor on every reference to the symbol in this buffer.
--- The primary cursor moves to the start of its own reference so that all
--- cursors line up.
function M.select_references()
  local buf = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = buf, method = 'textDocument/documentHighlight' })[1]
  if client == nil then return vim.notify('No language server with references', vim.log.levels.WARN) end

  local enc = client.offset_encoding
  local params = vim.lsp.util.make_position_params(0, enc)
  client:request('textDocument/documentHighlight', params, function(err, result)
    if err or not result or #result == 0 or vim.api.nvim_get_current_buf() ~= buf then return end

    local ns = vim.api.nvim_create_namespace('nvim.multicursor')
    local cursor = vim.pos.cursor(0)
    for _, hl in ipairs(result) do
      local range = vim.range.lsp(buf, hl.range, enc)
      if vim.range.has(range, cursor) then
        vim.api.nvim_win_set_cursor(0, { range.start_row + 1, range.start_col })
      else
        vim.api.nvim_buf_set_extmark(buf, ns, range.start_row, range.start_col, {})
      end
    end
  end, buf)
end

-- gm: track the most recently modified file buffers.
local modified = {}
vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI' }, {
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= '' or modified[1] == ev.buf then return end
    table.insert(modified, 1, ev.buf)
    modified[3] = nil
  end,
})

function M.last_modified()
  local cur = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(modified) do
    if buf ~= cur and vim.api.nvim_buf_is_valid(buf) then return vim.api.nvim_win_set_buf(0, buf) end
  end
  vim.notify('No other modified file')
end

return M
