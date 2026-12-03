-- ==========================================================
-- astroui.lua — тема Tokyo Night и палитра репозитория.
-- ==========================================================

---@type LazySpec
return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",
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
      colorscheme = "tokyonight-night",
      highlights = {
        -- ключ — vim.g.colors_name после :colorscheme tokyonight-night
        tokyonight = {
          NeoTreeNormal = { fg = "#c0caf5", bg = "#16161e" },
          NeoTreeNormalNC = { fg = "#c0caf5", bg = "#16161e" },
          NeoTreeWinSeparator = { fg = "#292e42", bg = "#16161e" },
          StatusLine = { fg = "#c0caf5", bg = "#1f2335" },
          StatusLineNC = { fg = "#565f89", bg = "#1f2335" },
          WinSeparator = { fg = "#292e42" },
          Pmenu = { fg = "#c0caf5", bg = "#1f2335" },
          PmenuSel = { fg = "#c0caf5", bg = "#2f334d" },
        },
      },
    },
  },
}
