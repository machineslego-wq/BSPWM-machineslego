---@type LazySpec
return {
  "brenoprata10/nvim-highlight-colors",
  opts = {
    -- Для каждого var(--...) плагин сканирует весь буфер в поисках объявления
    -- переменной. В theme.css таких использований много, из-за чего листание
    -- заметно тормозит. Обычные hex/rgb/hsl цвета продолжают подсвечиваться.
    enable_var_usage = false,
  },
}
