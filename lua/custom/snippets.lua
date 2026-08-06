-- 保存時に自動フォーマットが走ってスニペットが壊れるのを防ぐ
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = '*',
  callback = function()
    -- Neovim 0.10 以上の組み込みスニペットがアクティブなら強制終了
    if vim.snippet and vim.snippet.active() then
      vim.snippet.stop()
    end
  end,
  desc = 'Stop snippet session before saving to prevent extmark corruption',
})

vim.keymap.set({ 'i', 's' }, '<Tab>', function()
  if vim.snippet.active { direction = 1 } then
    return '<cmd>lua vim.snippet.jump(1)<cr>'
  end
  return '<Tab>'
end, { expr = true, silent = true })

vim.keymap.set({ 'i', 's' }, '<S-Tab>', function()
  if vim.snippet.active { direction = -1 } then
    return '<cmd>lua vim.snippet.jump(-1)<cr>'
  end
  return '<S-Tab>'
end, { expr = true, silent = true })

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'cpp', 'hpp', 'cc', 'cxx' },
  callback = function()
    local ocf_snippet = [[
class ${1:ClassName} {
 public:
  $1();
  ~$1();
  $1(const $1& other);
  $1& operator=(const $1& other);

 private:
   $0
};
]]
    vim.keymap.set('i', '<C-c>o', function()
      vim.snippet.expand(ocf_snippet)
    end, { buffer = true, desc = 'Expand OCF' })
  end,
})
