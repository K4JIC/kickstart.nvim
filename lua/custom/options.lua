local opt = vim.opt

-- relnum
opt.relativenumber = true

-- tab setting
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

opt.swapfile = false

opt.wrap = false

-- C++ のときだけ Google style (インデント2マス・スペース化) を適用
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'cpp', 'hpp' },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab = true
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function()
    vim.opt_local.conceallevel = 2
  end,
})
