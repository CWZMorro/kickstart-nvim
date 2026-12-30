-- Neo-tree: IDE-style file explorer
-- https://github.com/nvim-neo-tree/neo-tree.nvim

vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

vim.keymap.set('n', '<leader>e', '<Cmd>Neotree toggle reveal<CR>', { desc = 'Toggle File [E]xplorer', silent = true })
vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })

require('neo-tree').setup {
  window = {
    width = 30,
    mappings = {
      -- Free <space> so <leader> keymaps work without delay
      ['<space>'] = 'none',

      -- Vim-like navigation: h collapses / goes to parent, l opens / expands
      ['<cr>'] = 'none',
      ['l'] = 'open',
      ['h'] = function(state)
        local node = state.tree:get_node()
        if not node then return end
        if node.type == 'directory' and node:is_expanded() then
          require('neo-tree.sources.common.commands').close_node(state)
        else
          require('neo-tree.ui.renderer').focus_node(state, node:get_parent_id())
        end
      end,

      -- Vim fold-style expand/collapse
      ['z'] = 'none',
      ['za'] = 'toggle_node',
      ['zM'] = 'close_all_nodes',
      ['zR'] = 'expand_all_nodes',

      -- Vim-like file operations (j/k, d delete, y yank, x cut, p paste, u undo, q quit, / search are built-in)
      ['a'] = 'none',
      ['A'] = 'none',
      ['r'] = 'none',
      ['o'] = 'add', -- new file
      ['O'] = 'add_directory', -- new folder
      ['c'] = 'rename', -- change/rename
      ['K'] = 'show_file_details', -- file info (like LSP hover `K`)

      -- Standard Vim/Telescope split keys
      ['<C-v>'] = 'open_vsplit',
      ['<C-x>'] = 'open_split',
    },
  },
  filesystem = {
    -- Always highlight/reveal the file you are currently editing
    follow_current_file = { enabled = true },
    hijack_netrw_behavior = 'open_default',
    filtered_items = {
      hide_dotfiles = false,
      hide_gitignored = false,
    },
    window = {
      mappings = {
        ['\\'] = 'close_window',
        ['-'] = 'navigate_up', -- go up a directory (like netrw / Oil)
        ['f'] = 'none', -- keep `f` free for leap.nvim
        ['<C-x>'] = 'open_split',
        -- Clear default `o*` order-by submenus so `o` adds a file immediately
        ['o'] = 'add',
        ['oc'] = 'none',
        ['od'] = 'none',
        ['og'] = 'none',
        ['om'] = 'none',
        ['on'] = 'none',
        ['os'] = 'none',
        ['ot'] = 'none',
      },
    },
  },
}
