-- Project-wide search and replace. Requires ripgrep and sed on PATH.
vim.pack.add { gh 'nvim-pack/nvim-spectre' }

require('spectre').setup {}

-- Uppercase R avoids Telescope's existing <leader>sr resume mapping.
vim.keymap.set('n', '<leader>sR', function() require('spectre').open { select_word = true } end, { desc = 'Search and replace word (Spectre)' })
vim.keymap.set('x', '<leader>sR', function() require('spectre').open_visual() end, { desc = 'Search and replace selection (Spectre)' })
