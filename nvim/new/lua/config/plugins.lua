-- Rebuild treesitter parsers whenever nvim-treesitter is updated.
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/ellisonleao/gruvbox.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
})

-- Colours ---------------------------------------------------------------------

local palette = require('gruvbox').palette
local mode_hl = function(bg) return { fg = palette.dark0, bg = bg, bold = true, nocombine = true } end
require('gruvbox').setup({
  overrides = {
    MiniStatuslineModeNormal = mode_hl(palette.gray),
    MiniStatuslineModeVisual = mode_hl(palette.bright_orange),
    TabLine = { fg = palette.light4, bg = palette.dark1 },
    TabLineFill = { bg = palette.dark0_hard },
    TabLineSel = { fg = palette.light1, bg = palette.dark3, bold = true },
    TabLineSelAccent = { fg = palette.bright_yellow, bg = palette.dark3 },
    TabLineModified = { fg = palette.bright_orange, bg = palette.dark1 },
    TabLineSelModified = { fg = palette.bright_orange, bg = palette.dark3, bold = true },
  },
})
vim.cmd.colorscheme('gruvbox')

-- UI --------------------------------------------------------------------------

require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
MiniIcons.tweak_lsp_kind()

require('config.ui')
require('mini.notify').setup({ lsp_progress = { enable = true } })
vim.notify = MiniNotify.make_notify()

-- Editing ---------------------------------------------------------------------

require('mini.pairs').setup()

-- Helix-style match mode: ms / md / mr. Find/highlight are covered elsewhere.
require('mini.surround').setup({
  mappings = {
    add = 'ms',
    delete = 'md',
    replace = 'mr',
    find = '',
    find_left = '',
    highlight = '',
    suffix_last = '',
    suffix_next = '',
  },
})

-- Git hunks in the sign column. Navigation lives on ]g / [g (see keymaps).
require('mini.diff').setup({
  view = { style = 'sign' },
  mappings = {
    apply = '',
    reset = '',
    textobject = '',
    goto_first = '',
    goto_prev = '',
    goto_next = '',
    goto_last = '',
  },
})

-- Textobjects use Helix letters: f function, t type, a argument, c comment,
-- x tag, m closest pair, g change. `an`/`in` stay as the native treesitter
-- node selections, so mini.ai's "next/last" variants are disabled.
local ai = require('mini.ai')
local ts = ai.gen_spec.treesitter
ai.setup({
  n_lines = 500,
  search_method = 'cover_or_next',
  custom_textobjects = {
    f = ts({ a = '@function.outer', i = '@function.inner' }),
    t = ts({ a = '@class.outer', i = '@class.inner' }),
    c = ts({ a = '@comment.outer', i = '@comment.inner' }),
    x = { '<(%w-)%f[^<%w][^<>]->.-</%1>', '^<.->().*()</[^/]->$' },
    m = { { '%b()', '%b[]', '%b{}', '%b""', "%b''", '%b``' }, '^.().*().$' },
    g = function()
      local data = MiniDiff.get_buf_data(0)
      if data == nil then return {} end
      local regions = {}
      for _, h in ipairs(data.hunks) do
        if h.buf_count > 0 then
          local last = h.buf_start + h.buf_count - 1
          table.insert(regions, {
            from = { line = h.buf_start, col = 1 },
            to = { line = last, col = math.max(vim.fn.getline(last):len(), 1) },
            vis_mode = 'V',
          })
        end
      end
      return regions
    end,
  },
  mappings = {
    around_next = '',
    inside_next = '',
    around_last = '',
    inside_last = '',
    goto_left = '',
    goto_right = '',
  },
})

-- Jump labels for `gw`.
require('mini.jump2d').setup({
  spotter = require('mini.jump2d').gen_spotter.pattern('[^%s%p]+'),
  labels = 'abcdefghijklmnopqrstuvwxyz',
  view = { dim = true, n_steps_ahead = 1 },
  mappings = { start_jumping = '' },
})

-- Pickers ---------------------------------------------------------------------

require('config.pick')

require('mini.files').setup({
  mappings = { close = '<Esc>' },
  windows = { preview = true, width_preview = 50 },
})

-- Popup help --------------------------------------------------------------------

local clue = require('mini.clue')
clue.setup({
  triggers = {
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = '[' },
    { mode = { 'n', 'x' }, keys = ']' },
    { mode = { 'n', 'x' }, keys = 'm' },
    { mode = { 'n', 'x' }, keys = 'z' },
    { mode = { 'n', 'x' }, keys = "'" },
    { mode = { 'n', 'x' }, keys = '`' },
    { mode = { 'n', 'x' }, keys = '"' },
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    { mode = 'n', keys = '<C-w>' },
    { mode = 'i', keys = '<C-x>' },
  },
  clues = {
    { mode = 'n', keys = '<Leader>w', desc = '+Window' },
    clue.gen_clues.builtin_completion(),
    clue.gen_clues.g(),
    clue.gen_clues.marks(),
    clue.gen_clues.registers(),
    clue.gen_clues.square_brackets(),
    clue.gen_clues.windows({ submode_resize = true }),
    clue.gen_clues.z(),
  },
  -- Helix shows its infobox straight away.
  window = { delay = 0, config = { width = 'auto' } },
})
