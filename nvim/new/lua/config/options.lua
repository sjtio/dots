local o = vim.o

-- Helix: line-number = "relative", cursorline = true
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = 'yes:1'

-- Helix: cursor-shape.insert = "bar"
o.guicursor = 'n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor'

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.copyindent = true

o.ignorecase = true
o.smartcase = true
o.gdefault = true

o.scrolloff = 5
o.linebreak = true
o.virtualedit = 'block'
o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.confirm = true

o.showmode = false
o.showcmd = false
o.shortmess = o.shortmess .. 'I'
o.winborder = 'rounded'
o.conceallevel = 1

o.spell = true
o.spelllang = 'en_gb'

-- Folding is set per-buffer by treesitter; start with everything open.
o.foldlevelstart = 99
o.foldtext = ''

-- Native autocompletion from buffer words. Buffers with a language server use
-- LSP completion instead (see lsp.lua).
o.autocomplete = true
o.complete = '.^10,w^5,b^5'
o.completeopt = 'menuone,noselect,popup,fuzzy'
o.pumheight = 12

-- Experimental native message/cmdline UI.
require('vim._core.ui2').enable({})

-- Clear search highlight once the cursor moves away.
vim.cmd.packadd('nohlsearch')

-- Auto-save (Helix's editor.auto-save): write file buffers a second after a
-- change, and straight away when leaving the buffer or losing focus.
-- 'autowriteall' covers :quit, :edit and friends.
o.autowriteall = true

local function autosave(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local bo = vim.bo[buf]
  if not bo.modified or bo.buftype ~= '' or bo.readonly or not bo.modifiable then return end
  if vim.api.nvim_buf_get_name(buf) == '' then return end
  -- Don't write mid-insert; InsertLeave schedules another save.
  if buf == vim.api.nvim_get_current_buf() and vim.api.nvim_get_mode().mode:find('^i') then return end

  vim.b[buf].autosaving = true
  vim.api.nvim_buf_call(buf, function() vim.cmd('silent! lockmarks update') end)
  vim.b[buf].autosaving = false
end

local autosave_timer = assert(vim.uv.new_timer())
vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged' }, {
  callback = function(ev)
    autosave_timer:stop()
    autosave_timer:start(1000, 0, vim.schedule_wrap(function() autosave(ev.buf) end))
  end,
})
vim.api.nvim_create_autocmd({ 'BufLeave', 'FocusLost' }, {
  callback = function(ev) autosave(ev.buf) end,
})

vim.api.nvim_create_autocmd('TermOpen', {
  callback = function() vim.wo[0][0].spell = false end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function() vim.hl.hl_op() end,
})
