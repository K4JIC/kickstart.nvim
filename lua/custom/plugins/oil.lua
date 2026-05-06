return {
  'stevearc/oil.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  opts = {
    default_file_explorer = true,
    keymaps = {
      ['h'] = 'actions.parent',
      ['l'] = 'actions.select',
    },
    view_options = {
      show_hidden = true,
    },
  },
  keys = {
    { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' },
  },
}

