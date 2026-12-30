-- omp.nvim: persistent floating terminal for Oh My Pi (omp)
-- https://github.com/james-yap/omp.nvim

vim.pack.add { 'https://github.com/james-yap/omp.nvim' }

require('omp').setup {
  command = { 'omp' },
  keymaps = {
    open = 'gm',
    hide = '<C-q>',
    copy_path = 'gP',
    copy_path_with_position = 'gp',
  },
}
