-- ==========================================================
-- astroui.lua — тема Tokyo Night Day и светлая палитра.
-- ==========================================================

---@type LazySpec
return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "day",
      terminal_colors = true,
      styles = {
        comments = { italic = true },
        keywords = { italic = false },
        sidebars = "dark",
        floats = "dark",
      },
    },
  },
  {
    "AstroNvim/astroui",
    ---@type AstroUIOpts
    opts = {
      colorscheme = "tokyonight-day",
      highlights = {
        -- ключ — vim.g.colors_name после :colorscheme tokyonight-day
        tokyonight-day = {
          NeoTreeNormal = { fg = "#3760bf", bg = "#d0d5e3" },
          NeoTreeNormalNC = { fg = "#3760bf", bg = "#d0d5e3" },
          NeoTreeWinSeparator = { fg = "#c9cfdc", bg = "#d0d5e3" },
          StatusLine = { fg = "#3760bf", bg = "#d9dde8" },
          StatusLineNC = { fg = "#848cb5", bg = "#d9dde8" },
          WinSeparator = { fg = "#c9cfdc" },
          Pmenu = { fg = "#3760bf", bg = "#d9dde8" },
          PmenuSel = { fg = "#3760bf", bg = "#c9cfdc" },
        },
      },
    },
  },
}
