-- oil.nvim: edit your filesystem like a Neovim buffer
-- https://github.com/stevearc/oil.nvim

vim.pack.add { 'https://github.com/stevearc/oil.nvim' }

require('oil').setup {
  -- Keep neo-tree as the default directory explorer on startup (`nvim .`);
  -- set to true if you want Oil to hijack netrw instead.
  default_file_explorer = false,
}

vim.keymap.set('n', '-', '<cmd>Oil<CR>', { desc = 'Open parent directory (Oil)' })
