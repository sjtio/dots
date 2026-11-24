# Neovim config (Helix-flavoured)

Vim keymap, plus Helix's Space, `g`, `m`, `[` and `]` bindings. Built for Neovim nightly (0.13-dev).

## Requirements

- Neovim nightly (uses native multicursor, `vim.pack`, `vim.pos`/`vim.range`, `vim.treesitter.select`)
- `git`, `rg` (pickers)
- `tree-sitter` CLI + C compiler (parser installs via nvim-treesitter): `pacman -S tree-sitter-cli`
- Language servers on `PATH`. Servers listed in `lua/config/lsp.lua` are enabled only if their executable exists.

## Try it alongside the old config

```sh
ln -s ~/library/projects/dots/nvim/new ~/.config/nvim-new
NVIM_APPNAME=nvim-new nvim
```

Plugins install on first start. Versions are pinned in `nvim-pack-lock.json`; update with `:packupdate`.

## Layout

- `init.lua`: leader, loads modules
- `lua/config/options.lua`: options (from `helix/config.toml` and the old `init.lua`)
- `lua/config/plugins.lua`: `vim.pack` plugin list, colours, statusline, mini.nvim setup
- `lua/config/ui.lua`: statusline, tabline, terminal buffer names
- `lua/config/pick.lua`: mini.pick with a side-by-side preview pane
- `lua/config/treesitter.lua`: highlighting, folds, indent, on-demand parser installs
- `lua/config/lsp.lua`: servers, diagnostics, completion, signature help, format on save
- `lua/config/keymaps.lua`: all mappings
- `lua/config/helix.lua`: helpers for Helix commands with no built-in equivalent

## Plugins

- `mini.nvim`: pick, extra, clue, ai, surround, diff, files, jump2d, pairs, icons, statusline, notify
- `nvim-lspconfig`: server configs only (`vim.lsp.enable`)
- `nvim-treesitter` (main): parsers and queries
- `nvim-treesitter-textobjects` (main): textobject queries, used by mini.ai
- `gruvbox.nvim`: colourscheme

## Native features used

- Multicursor: `Q` toggle, `zq{motion}` place at every match, `<C-l>` clear, `gQ` restore, `]C`/`[C` cycle
- Treesitter selection: `an`/`in`/`]n`/`[n` in visual mode, plus `<M-o>`/`<M-i>`/`<M-n>`/`<M-p>`
- LSP completion (`vim.lsp.completion`) with snippets via `vim.snippet`
- `autocomplete` for buffer-word completion in non-LSP buffers
- ui2 message/cmdline UI (experimental)
- Built-in commenting, `nohlsearch` package

## Keys

Popup help (mini.clue) opens on `<Space>`, `g`, `m`, `[`, `]`, `z`, `'`, `` ` ``, `"`, `<C-w>`, `<C-r>`, `<C-x>`.

### Space

| Key | Action |
| --- | --- |
| `f` / `F` | File picker (git root / cwd) |
| `b` | Buffer picker |
| `j` | Jumplist picker |
| `s` / `S` | Document / workspace symbols |
| `d` / `D` | Buffer / workspace diagnostics |
| `g` | Changed files (`git status`) |
| `'` | Resume last picker |
| `/` | Live grep (git root) |
| `?` | Keymap palette |
| `a` | Code action |
| `k` | Hover |
| `r` | Rename |
| `h` | Multicursor on every reference to the symbol |
| `c` | Toggle comment |
| `e` / `E` | File explorer (git root / buffer dir) |
| `w` | Window mode (`<C-w>`) |
| `y` / `Y` | Yank to clipboard / to line end |
| `p` / `P` | Paste clipboard after / before |
| `R` | Replace with clipboard |

### Goto (`g`)

| Key | Action |
| --- | --- |
| `gg` / `ge` | First / last line |
| `gh` / `gs` / `gl` | Line start / first non-blank / line end |
| `gt` / `gc` / `gb` | Window top / centre / bottom |
| `gd` / `gD` / `gy` / `gi` / `gr` | Definition / declaration / type / implementation / references |
| `ga` / `gm` | Last accessed / last modified file |
| `gn` / `gp` | Next / previous buffer |
| `g.` | Last modification |
| `gw` | Jump to word (labels) |

LSP gotos jump directly when there is one result, otherwise open a picker.

### Match (`m`)

| Key | Action |
| --- | --- |
| `mm` | Matching bracket |
| `ms{motion}{char}` | Add surround (visual: `ms{char}`) |
| `md{char}` | Delete surround |
| `mr{old}{new}` | Replace surround |
| `mi{obj}` / `ma{obj}` | Select inside / around textobject |

Textobjects: `f` function, `t` type, `a` argument, `c` comment, `x` tag, `m` closest pair, `g` git change, plus Vim's `w`, `W`, `p`, `(`, `[`, `"` etc.

### Unimpaired (`[` / `]`)

| Key | Action |
| --- | --- |
| `]d` `[d` / `]D` `[D` | Diagnostic / last, first diagnostic |
| `]f` `[f` | Function |
| `]t` `[t` | Type |
| `]a` `[a` | Argument |
| `]c` `[c` | Comment (diff change in diff mode) |
| `]p` `[p` | Paragraph |
| `]g` `[g` / `]G` `[G` | Git change / last, first change |
| `]<Space>` `[<Space>` | Blank line below / above |

### Other

- `H` / `L`: first non-blank / line end
- `<M-h>`/`<M-Left>`, `<M-l>`/`<M-Right>`: previous / next tab (also in insert and terminal mode)
- `jk` (any case): escape
- Insert: `<Tab>`/`<S-Tab>` cycle completions or snippet fields, `<CR>` accepts, `<C-s>` signature help

## Overridden Vim defaults

- `m{a,i,m,s,d,r}` no longer set marks; other mark letters still work
- `ge`, `gh`, `gs`, `gt`, `gn`, `gp`, `gi`, `ga`, `gm`, `gw`, `gr` follow Helix
- Normal-mode `gc`/`gcc` are gone (use `<Space>c`); visual `gc` and the `gc` textobject still comment
- `gra`/`gri`/`grn`/`grr`/`grt`/`grx` removed
- `]a`/`[a` (arglist), `]t`/`[t` (tags) replaced

## Behaviour notes

- Pickers show a live preview of the current item on the right. `<Tab>` still toggles mini.pick's full-size preview.
- Statusline modes use Helix names (`NOR`, `INS`, `VIS`, `VLINE`, `VBLOCK`). Normal is grey, visual orange.
- Spell checking is off in terminal buffers.
- Auto-save: file buffers are written 1 s after a change and when leaving the buffer or losing focus. Auto-saves skip format-on-save; `:w` still formats.
- Terminals are labelled with the title the program sets (fish: current command + cwd), falling back to the start command, e.g. `lazygit`.
- Tabline lists Vim tab pages (shown when there are 2+), with icon, window count and a modified marker.
- Format on save when the server supports it. Disable with `vim.g.autoformat = false` or `vim.b.autoformat = false`.
- Missing treesitter parsers install automatically when a file of that type is opened.
- Popup help delay is 0 ms (`window.delay` in `plugins.lua`).
