local keymap = vim.keymap.set

keymap('i', 'jk', '<Esc>', { desc = 'Exit insert mode with jk' })
keymap('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
