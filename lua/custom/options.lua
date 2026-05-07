local opt = vim.opt

-- relnum
opt.relativenumber = true

-- tab setting
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

opt.swapfile = false

vim.api.nvim_create_autocmd('FileType', {
	pattern = 'markdown',
	callback = function()
		vim.opt_local.conceallevel = 2
	end,
})
