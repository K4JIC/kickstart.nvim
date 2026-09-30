return {
  'stevearc/conform.nvim',
  opts = function(_, opts)
    local function is_cpp_or_hpp(bufnr)
      local bufname = vim.api.nvim_buf_get_name(bufnr)
      local ext = vim.fn.fnamemodify(bufname, ':e'):lower()
      return ext == 'cpp' or ext == 'hpp'
    end

    opts.formatters_by_ft = opts.formatters_by_ft or {}
    opts.formatters_by_ft.c = function(bufnr)
      if is_cpp_or_hpp(bufnr) then
        return { 'clang-format' }
      end
      return {}
    end
    opts.formatters_by_ft.cpp = function(bufnr)
      if is_cpp_or_hpp(bufnr) then
        return { 'clang-format' }
      end
      return {}
    end

    local old_format_on_save = opts.format_on_save
    opts.format_on_save = function(bufnr)
      local ft = vim.bo[bufnr].filetype
      if (ft == 'c' or ft == 'cpp') and not is_cpp_or_hpp(bufnr) then
        return nil
      end
      if type(old_format_on_save) == 'function' then
        return old_format_on_save(bufnr)
      elseif old_format_on_save then
        return old_format_on_save
      end
    end
  end,
  keys = {
    {
      '<leader>f',
      function()
        local bufnr = vim.api.nvim_get_current_buf()
        local ft = vim.bo[bufnr].filetype
        if ft == 'c' or ft == 'cpp' then
          local ext = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':e'):lower()
          if ext ~= 'cpp' and ext ~= 'hpp' then
            return
          end
        end
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
}
