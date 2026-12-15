-- Customize Mason

---@type LazySpec
return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  opts = {
    -- clang-format ставится глобально через npm: Mason-провайдер pypi для него
    -- падает и подвешивает запуск nvim на ~30 секунд.
    ensure_installed = {},
  },
}
