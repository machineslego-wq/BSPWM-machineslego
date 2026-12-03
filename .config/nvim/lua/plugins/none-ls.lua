-- Customize None-ls sources

---@type LazySpec
return {
  "nvimtools/none-ls.nvim",
  opts = function(_, opts)
    local null_ls = require "null-ls"

    -- Prettier и плагины стоят глобально через npm:
    --   npm i -g prettier @prettier/plugin-xml @prettier/plugin-php prettier-plugin-toml
    -- Prettier 3 не ищет плагины в глобальном npm, поэтому пути передаются явно.
    local npm_root = vim.fn.systemlist("npm root -g")[1] or ""
    local function npm_plugin(path) return npm_root .. "/" .. path end

    opts.sources = require("astrocore").list_insert_unique(opts.sources, {
      null_ls.builtins.formatting.prettier.with {
        extra_filetypes = { "xml", "toml", "php" },
        extra_args = {
          "--plugin", npm_plugin "@prettier/plugin-xml/src/plugin.js",
          "--plugin", npm_plugin "@prettier/plugin-php/src/index.mjs",
          "--plugin", npm_plugin "prettier-plugin-toml/lib/index.js",
        },
      },
      null_ls.builtins.formatting.clang_format,
    })
  end,
}
