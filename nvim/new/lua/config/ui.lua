-- Statusline and tabline.

--- Display name for a buffer. Terminals use the title set by the running
--- program (fish sets it to the current command), falling back to the
--- command the terminal was started with.
local function buf_label(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype == 'terminal' then
    local title = vim.b[buf].term_title or ''
    if title ~= '' and not vim.startswith(title, 'term://') then return title end
    local cmd = name:match('^term://.-//%d+:(.*)$') or name
    return vim.fs.basename(vim.split(cmd, ' ')[1])
  end
  return name == '' and '[No Name]' or vim.fn.fnamemodify(name, ':t')
end

-- Statusline -------------------------------------------------------------------

-- Helix-style mode names. Otherwise the same as mini.statusline's default.
local modes = {
  ['n'] = 'NOR',
  ['i'] = 'INS',
  ['v'] = 'VIS',
  ['V'] = 'VLINE',
  ['\22'] = 'VBLOCK',
  ['s'] = 'SEL',
  ['S'] = 'SLINE',
  ['\19'] = 'SBLOCK',
  ['R'] = 'REP',
  ['c'] = 'CMD',
  ['r'] = 'PROMPT',
  ['!'] = 'SHELL',
  ['t'] = 'TERM',
}

local statusline = require('mini.statusline')
statusline.setup({
  content = {
    active = function()
      local _, mode_group = statusline.section_mode({})
      local mode = modes[vim.fn.mode():sub(1, 1)] or 'UNK'
      local git = statusline.section_git({ trunc_width = 40 })
      local diff = statusline.section_diff({ trunc_width = 75 })
      local diagnostics = statusline.section_diagnostics({ trunc_width = 75 })
      local lsp = statusline.section_lsp({ trunc_width = 75 })
      local filename = vim.bo.buftype == 'terminal' and buf_label(0)
        or statusline.section_filename({ trunc_width = 140 })
      local fileinfo = statusline.section_fileinfo({ trunc_width = 120 })
      local location = statusline.section_location({ trunc_width = 75 })
      local search = statusline.section_searchcount({ trunc_width = 75 })

      return statusline.combine_groups({
        { hl = mode_group, strings = { mode } },
        { hl = 'MiniStatuslineDevinfo', strings = { git, diff, diagnostics, lsp } },
        '%<',
        { hl = 'MiniStatuslineFilename', strings = { filename } },
        '%=',
        { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
        { hl = mode_group, strings = { search, location } },
      })
    end,
  },
})

-- Tabline ----------------------------------------------------------------------
-- One entry per tab page, named after the buffer in its focused window.
-- Shown only when there is more than one tab. Colours are in plugins.lua.

function _G.config_tabline()
  local parts = {}
  local current = vim.api.nvim_get_current_tabpage()
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local is_current = tab == current
    local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
    local label = buf_label(buf)
    if vim.fn.strchars(label) > 30 then label = vim.fn.strcharpart(label, 0, 29) .. '…' end

    local icon = vim.bo[buf].buftype == 'terminal' and '' or MiniIcons.get('file', label)
    local n_wins = #vim.tbl_filter(
      function(w) return vim.api.nvim_win_get_config(w).relative == '' end,
      vim.api.nvim_tabpage_list_wins(tab)
    )

    local hl = is_current and '%#TabLineSel#' or '%#TabLine#'
    local hl_mod = is_current and '%#TabLineSelModified#' or '%#TabLineModified#'
    local accent = is_current and '%#TabLineSelAccent#▎' or '%#TabLine# '

    table.insert(parts, ('%%%dT%s%s%d %s %s%s%s%s '):format(
      i,
      accent,
      hl,
      i,
      icon,
      label,
      n_wins > 1 and (' [' .. n_wins .. ']') or '',
      vim.bo[buf].modified and (hl_mod .. ' ●') or '',
      hl
    ))
  end
  return table.concat(parts) .. '%#TabLineFill#%T'
end

vim.o.showtabline = 1
vim.o.tabline = '%!v:lua.config_tabline()'

-- Terminal titles change without any event that redraws the tabline/statusline.
local timer = assert(vim.uv.new_timer())
local last_titles = ''
timer:start(1000, 1000, vim.schedule_wrap(function()
  local titles = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == 'terminal' then table.insert(titles, vim.b[buf].term_title or '') end
  end
  local joined = table.concat(titles, '\0')
  if joined ~= last_titles then
    last_titles = joined
    vim.cmd('redrawtabline | redrawstatus!')
  end
end))
