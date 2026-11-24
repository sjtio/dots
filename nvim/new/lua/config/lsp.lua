-- Server configs come from nvim-lspconfig's lsp/ directory. A server is only
-- enabled when its executable is on PATH, so this list can stay generous.
local servers = {
  basedpyright = 'basedpyright-langserver',
  bashls = 'bash-language-server',
  clangd = 'clangd',
  fish_lsp = 'fish-lsp',
  gopls = 'gopls',
  jsonls = 'vscode-json-language-server',
  lua_ls = 'lua-language-server',
  marksman = 'marksman',
  nil_ls = 'nil',
  ruff = 'ruff',
  rust_analyzer = 'rust-analyzer',
  taplo = 'taplo',
  tinymist = 'tinymist',
  ts_ls = 'typescript-language-server',
  yamlls = 'yaml-language-server',
  zls = 'zls',
}

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    },
  },
})

for name, exe in pairs(servers) do
  if vim.fn.executable(exe) == 1 then vim.lsp.enable(name) end
end

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2 },
  float = { source = 'if_many' },
  jump = { on_jump = function(_, buf) vim.diagnostic.open_float({ bufnr = buf, scope = 'cursor' }) end },
})

-- Helix formats on save when a formatter is available. `:let g:autoformat = 0`
-- (or vim.b.autoformat for one buffer) turns that off. Auto-saves (see
-- options.lua) don't format, so text doesn't shift while editing.
vim.g.autoformat = true

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local buf = ev.buf

    -- LSP completion as you type. 'autocomplete' is turned off for the buffer
    -- because it drops the LSP item data needed for snippets/auto-imports.
    if client:supports_method('textDocument/completion') then
      local provider = client.server_capabilities.completionProvider
      local chars = vim.list_extend({}, provider.triggerCharacters or {})
      for c in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_'):gmatch('.') do
        table.insert(chars, c)
      end
      provider.triggerCharacters = chars
      vim.bo[buf].autocomplete = false
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end

    -- Show signature help as you type, like Helix.
    local sig = client.server_capabilities.signatureHelpProvider
    if sig and sig.triggerCharacters then
      vim.api.nvim_create_autocmd('InsertCharPre', {
        buffer = buf,
        callback = function()
          if vim.list_contains(sig.triggerCharacters, vim.v.char) then
            vim.schedule(function() vim.lsp.buf.signature_help({ focusable = false, silent = true }) end)
          end
        end,
      })
    end

    if client:supports_method('textDocument/formatting')
      and not client:supports_method('textDocument/willSaveWaitUntil') then
      vim.api.nvim_create_autocmd('BufWritePre', {
        buffer = buf,
        callback = function()
          if vim.b[buf].autoformat == false or not vim.g.autoformat or vim.b[buf].autosaving then return end
          vim.lsp.buf.format({ bufnr = buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
  end,
})
