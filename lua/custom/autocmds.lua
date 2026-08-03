-- Show diagnostic float on cursor hold
vim.api.nvim_create_autocmd('CursorHold', {
  desc = 'Show diagnostic float on cursor hold',
  group = vim.api.nvim_create_augroup('custom-diagnostic-hover', { clear = true }),
  callback = function()
    vim.diagnostic.open_float(nil, { focusable = false })
  end,
})
