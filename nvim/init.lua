vim.pack.add({
    'https://github.com/lewis6991/gitsigns.nvim',

    'https://github.com/romainl/vim-cool',

    'https://github.com/morhetz/gruvbox',

    'https://github.com/nvim-tree/nvim-web-devicons', --required by ...
    'https://github.com/nvim-lualine/lualine.nvim',

    'https://github.com/nvim-treesitter/nvim-treesitter', -- run TSUpdate

    'https://github.com/nvim-lua/plenary.nvim', -- required by telescope
    'https://github.com/telescope-fzf-native.nvim', -- required by telescope
    'https://github.com/nvim-telescope/telescope.nvim'
  })


vim.cmd.colorscheme('gruvbox')
vim.g.gruvbox_italic = 1

require'nvim-treesitter.configs'.setup { auto_install = true }

require('lualine').setup{ options = { section_separators = '', component_separators = { left = '|', right = '|'},  } }
require('gitsigns').setup()

vim.g.netrw_browser_viewer = "firefox"

vim.opt.inccommand = 'nosplit'
vim.opt.termguicolors = true
vim.opt.copyindent = true

vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.tabstop = 4

vim.opt.shortmess:append({ I = true })
vim.opt.gdefault = true
vim.opt.virtualedit = 'block'

vim.opt.cursorline = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.showmatch = true
vim.opt.signcolumn = 'yes:1'
vim.opt.showmode = false
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.scrolloff = 5
vim.opt.showcmd  = false

vim.opt.conceallevel = 1
vim.opt.linebreak = true
vim.opt.spell = true
vim.opt.spelllang = 'en_gb'

vim.keymap.set('n', 'H', '^')
vim.keymap.set('n', 'L', '$')
vim.keymap.set('n', '<C-h>', 'H')
vim.keymap.set('n', '<C-l>', 'L')

vim.keymap.set({'n', 'v'}, ';', ':')
vim.keymap.set({'n', 'v'}, ':', ';')

vim.keymap.set({'i', 'v'}, 'jk', '<esc>')
vim.keymap.set({'i', 'v'}, 'jK', '<esc>')
vim.keymap.set({'i', 'v'}, 'JK', '<esc>')
vim.keymap.set({'i', 'v'}, 'Jk', '<esc>')
vim.keymap.set({'i', 'v'}, 'Kj', '<esc>')
vim.keymap.set({'i', 'v'}, 'KJ', '<esc>')
vim.keymap.set({'i', 'v'}, 'kJ', '<esc>')
vim.keymap.set({'i', 'v'}, 'kj', '<esc>')

vim.keymap.set({'n', 'v'}, '<C-b>', ':Telescope buffers')
vim.keymap.set({'n', 'v'}, ':', ';')

vim.g.mapleader = ","
vim.g.maplocalleader = "\\"

local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>f', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>g', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>b', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>h', builtin.help_tags, { desc = 'Telescope help tags' })
