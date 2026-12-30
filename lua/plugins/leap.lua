-- leap.nvim: 2-character motion plugin
-- https://codeberg.org/andyg/leap.nvim

vim.pack.add { 'https://codeberg.org/andyg/leap.nvim' }

-- Replace `f` with Leap in normal, visual, and operator-pending modes
vim.keymap.set({ 'n', 'x', 'o' }, 'f', '<Plug>(leap)', { desc = 'Leap' })
