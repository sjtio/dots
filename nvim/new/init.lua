-- Helix-flavoured Neovim config. Requires Neovim nightly (0.13-dev).

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require('config.options')
require('config.plugins')
require('config.treesitter')
require('config.lsp')
require('config.keymaps')
