return {
  'stevearc/oil.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },

  -- change default filer
  lazy = false,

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

