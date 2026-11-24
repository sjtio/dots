-- mini.pick with a Helix-style layout: item list on the left, preview of the
-- current item on the right. mini.pick only previews inside its own window,
-- so the preview pane is a separate float kept in sync with the current item.

local preview = { win = nil, fn = nil }

local function layout()
  local height = math.floor(0.7 * vim.o.lines)
  local width = math.floor(0.85 * vim.o.columns)
  local list_width = math.floor(0.45 * width)
  return {
    height = height,
    row = math.floor(0.5 * (vim.o.lines - height)),
    col = math.floor(0.5 * (vim.o.columns - width)),
    list_width = list_width,
    -- Both windows have a border, which takes two columns each.
    preview_width = width - list_width - 4,
  }
end

local function render()
  if preview.win == nil or not vim.api.nvim_win_is_valid(preview.win) then return end
  local matches = MiniPick.get_picker_matches() or {}

  -- The buffer must be shown in the window before previewing, so the preview
  -- function can position the cursor on the item's line.
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'
  vim.api.nvim_win_set_buf(preview.win, buf)
  if matches.current ~= nil then pcall(preview.fn, buf, matches.current) end
end

-- Replacements for the built-in movement actions that also refresh the preview.
local function move(step)
  return function()
    local matches = MiniPick.get_picker_matches()
    local inds = matches and matches.all_inds or {}
    if #inds == 0 then return end

    local pos = 1
    for i, ind in ipairs(inds) do
      if ind == matches.current_ind then
        pos = i
        break
      end
    end
    local target = step == nil and 1 or (pos - 1 + step) % #inds + 1
    MiniPick.set_picker_match_inds({ inds[target] }, 'current')
    render()
  end
end

local group = vim.api.nvim_create_augroup('config.pick', {})

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MiniPickStart',
  callback = function()
    local opts = MiniPick.get_picker_opts() or {}
    preview.fn = opts.source.preview or MiniPick.default_preview

    local l = layout()
    preview.win = vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), false, {
      relative = 'editor',
      row = l.row,
      col = l.col + l.list_width + 2,
      height = l.height,
      width = l.preview_width,
      focusable = false,
      style = 'minimal',
      title = ' Preview ',
      zindex = 251,
    })
    render()
  end,
})

vim.api.nvim_create_autocmd('User', { group = group, pattern = 'MiniPickMatch', callback = render })

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MiniPickStop',
  callback = function()
    if preview.win ~= nil and vim.api.nvim_win_is_valid(preview.win) then
      vim.api.nvim_win_close(preview.win, true)
    end
    preview.win = nil
  end,
})

require('mini.pick').setup({
  mappings = {
    move_down = '',
    move_up = '',
    move_start = '',
    preview_down = { char = '<C-n>', func = move(1) },
    preview_down_alt = { char = '<Down>', func = move(1) },
    preview_up = { char = '<C-p>', func = move(-1) },
    preview_up_alt = { char = '<Up>', func = move(-1) },
    preview_start = { char = '<C-g>', func = move(nil) },
    preview_start_alt = { char = '<Home>', func = move(nil) },
  },
  window = {
    config = function()
      local l = layout()
      return { anchor = 'NW', height = l.height, width = l.list_width, row = l.row, col = l.col }
    end,
  },
})

require('mini.extra').setup()
vim.ui.select = MiniPick.ui_select
