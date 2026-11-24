local helix = require('config.helix')

local map = vim.keymap.set
local nx, nxo = { 'n', 'x' }, { 'n', 'x', 'o' }

-- Make room for Helix's g/m bindings: remove the default `gr*` LSP maps (now
-- on gr / Space) and normal-mode `gcc` (commenting is Space-c). Visual and
-- operator-pending `gc` still comment.
for _, lhs in ipairs({ 'gra', 'gri', 'grn', 'grr', 'grt', 'grx' }) do
  pcall(vim.keymap.del, nx, lhs)
end
pcall(vim.keymap.del, 'n', 'gcc')

-- General ----------------------------------------------------------------------

-- From helix/config.toml
map(nxo, 'H', '^', { desc = 'First non-blank' })
map({ 'n', 'o' }, 'L', '$', { desc = 'Line end' })
map('x', 'L', 'g_', { desc = 'Line end' })

map({ 'i', 'x' }, { 'jk', 'jK', 'JK', 'Jk', 'kj', 'kJ', 'KJ', 'Kj' }, '<Esc>')

-- Tabs. Also work from insert and terminal mode.
map({ 'n', 'x', 'i', 't' }, { '<M-h>', '<M-Left>' }, '<Cmd>tabprevious<CR>', { desc = 'Previous tab' })
map({ 'n', 'x', 'i', 't' }, { '<M-l>', '<M-Right>' }, '<Cmd>tabnext<CR>', { desc = 'Next tab' })

-- Treesitter selection (Helix Alt-o / Alt-i / Alt-n / Alt-p)
local function ts_select(target)
  return function() vim.treesitter.select(target, vim.v.count1) end
end
map(nx, '<M-o>', ts_select('parent'), { desc = 'Expand selection' })
map(nx, '<M-i>', ts_select('child'), { desc = 'Shrink selection' })
map(nx, '<M-n>', ts_select('next'), { desc = 'Select next sibling' })
map(nx, '<M-p>', ts_select('prev'), { desc = 'Select previous sibling' })

-- Completion: Tab/S-Tab cycle, Enter accepts.
map('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then return '<C-n>' end
  if vim.snippet.active({ direction = 1 }) then return '<Cmd>lua vim.snippet.jump(1)<CR>' end
  return '<Tab>'
end, { expr = true })
map('i', '<S-Tab>', function()
  if vim.fn.pumvisible() == 1 then return '<C-p>' end
  if vim.snippet.active({ direction = -1 }) then return '<Cmd>lua vim.snippet.jump(-1)<CR>' end
  return '<S-Tab>'
end, { expr = true })
map('i', '<CR>', function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1 then return '<C-y>' end
  return '<CR>'
end, { expr = true })

-- Space mode -----------------------------------------------------------------

local pick, extra = MiniPick.builtin, MiniExtra.pickers

map('n', '<Leader>f', function() pick.files(nil, { source = { cwd = helix.root() } }) end, { desc = 'File picker' })
map('n', '<Leader>F', function() pick.files() end, { desc = 'File picker (cwd)' })
map('n', '<Leader>b', function() pick.buffers() end, { desc = 'Buffer picker' })
map('n', '<Leader>j', function() extra.list({ scope = 'jump' }) end, { desc = 'Jumplist picker' })
map('n', '<Leader>s', function() extra.lsp({ scope = 'document_symbol' }) end, { desc = 'Symbol picker' })
map('n', '<Leader>S', function() extra.lsp({ scope = 'workspace_symbol_live' }) end, { desc = 'Workspace symbol picker' })
map('n', '<Leader>d', function() extra.diagnostic({ scope = 'current' }) end, { desc = 'Diagnostic picker' })
map('n', '<Leader>D', function() extra.diagnostic({ scope = 'all' }) end, { desc = 'Workspace diagnostic picker' })
map('n', '<Leader>g', helix.changed_files, { desc = 'Changed file picker' })
map('n', "<Leader>'", function() pick.resume() end, { desc = 'Last picker' })
map('n', '<Leader>/', function() pick.grep_live(nil, { source = { cwd = helix.root() } }) end, { desc = 'Global search' })
map('n', '<Leader>?', function() extra.keymaps() end, { desc = 'Command palette' })

map(nx, '<Leader>a', vim.lsp.buf.code_action, { desc = 'Code action' })
map('n', '<Leader>k', vim.lsp.buf.hover, { desc = 'Hover' })
map('n', '<Leader>r', vim.lsp.buf.rename, { desc = 'Rename symbol' })
map('n', '<Leader>h', helix.select_references, { desc = 'Select references (multicursor)' })

map('n', '<Leader>e', function() MiniFiles.open(helix.root()) end, { desc = 'File explorer (root)' })
map('n', '<Leader>E', function()
  local name = vim.api.nvim_buf_get_name(0)
  MiniFiles.open(name ~= '' and name or nil, false)
end, { desc = 'File explorer (buffer dir)' })

map('n', '<Leader>w', '<C-w>', { remap = true, desc = '+Window' })

map(nx, '<Leader>y', '"+y', { desc = 'Yank to clipboard' })
map('n', '<Leader>Y', '"+Y', { desc = 'Yank to line end to clipboard' })
map(nx, '<Leader>p', '"+p', { desc = 'Paste clipboard after' })
map(nx, '<Leader>P', '"+P', { desc = 'Paste clipboard before' })
map('n', '<Leader>R', 'v"+P', { desc = 'Replace with clipboard' })
map('x', '<Leader>R', '"+P', { desc = 'Replace with clipboard' })

local comment = function() return require('vim._comment').operator() end
map('n', '<Leader>c', function() return comment() .. '_' end, { expr = true, desc = 'Comment line' })
map('x', '<Leader>c', comment, { expr = true, desc = 'Comment selection' })

-- Goto mode --------------------------------------------------------------------

map(nx, 'ge', 'G', { desc = 'Last line' })
map(nx, 'gh', '0', { desc = 'Line start' })
map('n', 'gl', '$', { desc = 'Line end' })
map('x', 'gl', 'g_', { desc = 'Line end' })
map(nx, 'gs', '^', { desc = 'First non-blank' })
map(nx, 'gt', 'H', { desc = 'Window top' })
map('n', 'gc', 'M', { desc = 'Window centre' })
map(nx, 'gb', 'L', { desc = 'Window bottom' })

map('n', 'gd', helix.lsp_goto('definition'), { desc = 'Definition' })
map('n', 'gD', helix.lsp_goto('declaration'), { desc = 'Declaration' })
map('n', 'gy', helix.lsp_goto('type_definition'), { desc = 'Type definition' })
map('n', 'gr', helix.lsp_goto('references'), { desc = 'References' })
map('n', 'gi', helix.lsp_goto('implementation'), { desc = 'Implementation' })

map('n', 'ga', '<C-^>', { desc = 'Last accessed file' })
map('n', 'gm', helix.last_modified, { desc = 'Last modified file' })
map('n', 'gn', '<Cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', 'gp', '<Cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', 'g.', '`.', { desc = 'Last modification' })
map(nxo, 'gw', function() MiniJump2d.start() end, { desc = 'Jump to word' })

-- Match mode -------------------------------------------------------------------
-- ms / md / mr come from mini.surround (see plugins.lua).

map(nx, 'mm', '%', { desc = 'Matching bracket' })
map('n', 'ma', 'va', { remap = true, desc = 'Select around textobject' })
map('n', 'mi', 'vi', { remap = true, desc = 'Select inside textobject' })
map('x', 'ma', 'a', { remap = true, desc = 'Select around textobject' })
map('x', 'mi', 'i', { remap = true, desc = 'Select inside textobject' })

-- Unimpaired ([ / ]) -----------------------------------------------------------
-- ]d [d ]D [D ]<Space> [<Space> are Neovim defaults.

local function textobject(id, dir)
  return function()
    MiniAi.move_cursor('left', 'a', id, { search_method = dir, n_times = vim.v.count1 })
  end
end

local function bracket(key, id, name)
  map(nxo, ']' .. key, textobject(id, 'next'), { desc = 'Next ' .. name })
  map(nxo, '[' .. key, textobject(id, 'prev'), { desc = 'Previous ' .. name })
end

bracket('f', 'f', 'function')
bracket('t', 't', 'type')
bracket('a', 'a', 'argument')

-- ]c / [c keep their diff-mode meaning.
map(nxo, ']c', function()
  if vim.wo.diff then return vim.cmd.normal({ ']c', bang = true }) end
  textobject('c', 'next')()
end, { desc = 'Next comment' })
map(nxo, '[c', function()
  if vim.wo.diff then return vim.cmd.normal({ '[c', bang = true }) end
  textobject('c', 'prev')()
end, { desc = 'Previous comment' })

map(nxo, ']p', '}', { desc = 'Next paragraph' })
map(nxo, '[p', '{', { desc = 'Previous paragraph' })

map(nx, ']g', function() MiniDiff.goto_hunk('next') end, { desc = 'Next change' })
map(nx, '[g', function() MiniDiff.goto_hunk('prev') end, { desc = 'Previous change' })
map(nx, ']G', function() MiniDiff.goto_hunk('last') end, { desc = 'Last change' })
map(nx, '[G', function() MiniDiff.goto_hunk('first') end, { desc = 'First change' })
