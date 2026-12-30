-- lazydev.nvim: fast, on-demand LuaLS workspace/library loading for Neovim config
-- https://github.com/folke/lazydev.nvim

vim.pack.add { 'https://github.com/folke/lazydev.nvim' }
require('lazydev').setup {
  library = {
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
  },
}
