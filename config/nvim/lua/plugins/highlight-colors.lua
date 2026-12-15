---@type LazySpec
return {
  "brenoprata10/nvim-highlight-colors",
  opts = {
    -- Для каждого var(--...) плагин сканирует весь буфер в поисках объявления
    -- переменной. В theme.css таких использований много, из-за чего листание
    -- заметно тормозит. Обычные hex/rgb/hsl цвета продолжают подсвечиваться.
    enable_var_usage = false,
  },
  init = function()
    -- snacks.words на каждом CursorMoved перебирает все LSP-extmarks в буфере;
    -- в длинных CSS-файлах это заметно тормозит листание.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TnCssPerf", { clear = true }),
      pattern = { "css", "scss", "less" },
      callback = function(args)
        vim.b[args.buf].snacks_words = false
      end,
    })
  end,
  config = function(_, opts)
    require("nvim-highlight-colors").setup(opts)
    local utils = require("nvim-highlight-colors.utils")
    local orig = utils.highlight_with_lsp
    utils.highlight_with_lsp = function(bufnr, ns_id, positions, options)
      local ft = vim.bo[bufnr].filetype
      if ft == "css" or ft == "scss" or ft == "less" then
        -- cssls отвечает documentColor на каждый WinScrolled и перекрашивает
        -- весь файл; для CSS хватает встроенных hex/rgb/hsl-паттернов плагина.
        return
      end
      return orig(bufnr, ns_id, positions, options)
    end
  end,
}
