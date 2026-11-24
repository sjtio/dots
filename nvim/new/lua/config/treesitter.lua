local nts = require('nvim-treesitter')

-- Parsers are compiled by nvim-treesitter, which needs the tree-sitter CLI.
local can_install = vim.fn.executable('tree-sitter') == 1

if can_install then
  nts.install({
    'bash', 'c', 'cpp', 'css', 'diff', 'fish', 'git_config', 'git_rebase',
    'gitcommit', 'gitignore', 'go', 'html', 'javascript', 'json', 'lua',
    'markdown', 'markdown_inline', 'python', 'query', 'regex', 'rust', 'toml',
    'tsx', 'typescript', 'vim', 'vimdoc', 'yaml',
  })
end

local function attach(buf, lang)
  if not pcall(vim.treesitter.start, buf, lang) then return false end
  vim.wo[0][0].foldmethod = 'expr'
  vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  if vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
  return true
end

-- Start treesitter for every filetype with a parser, installing missing
-- parsers on first use (like Helix's bundled grammars, but on demand).
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang == nil or attach(ev.buf, lang) then return end
    if not can_install or not vim.list_contains(nts.get_available(), lang) then return end

    nts.install({ lang }):await(vim.schedule_wrap(function()
      if vim.api.nvim_buf_is_valid(ev.buf) then
        vim.api.nvim_buf_call(ev.buf, function() attach(ev.buf, lang) end)
      end
    end))
  end,
})
