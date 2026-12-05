-- Obsidian в Neovim: тот же vault, что у приложения на телефоне.
-- Vault: ~/Syncthing/pentegrammez_vault (синхронизация — Syncthing).
-- Справка: docs/obsidian.md, в терминале — rice-doc obsidian.
-- Плагины: obsidian.nvim (ссылки, backlinks, теги, ежедневки, шаблоны)
-- и render-markdown.nvim (заголовки, чекбоксы, таблицы, формулы в буфере).

---@type LazySpec
return {
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    ft = "markdown",
    opts = {
      legacy_commands = false,
      -- Статусную строку рисует heirline, подписи и чекбоксы — render-markdown.
      ui = { enable = false },
      statusline = { enabled = false },
      picker = { name = "snacks.picker" },

      workspaces = {
        { name = "pentegrammez", path = "~/Syncthing/pentegrammez_vault" },
      },

      -- Новые заметки и ежедневки — в 00_Inbox, как в настройках Obsidian.
      notes_subdir = "00_Inbox",
      new_notes_location = "notes_subdir",
      -- Имя файла из заголовка; штатный title_id сохраняет юникод (кириллицу),
      -- пробелы превращает в дефис, запрещённые для ФС символы вырезает.
      -- require внутри функции: на этапе чтения этого файла плагина ещё нет в rtp.
      note_id_func = function(title, dir)
        return require("obsidian.builtin").title_id(title, dir)
      end,

      -- В vault включены useMarkdownLinks + newLinkFormat: absolute:
      -- ссылки вида [текст](20_Workflow/Личное/Заметка.md), пробелы → %20.
      link = { style = "markdown", format = "absolute", auto_update = true },

      -- Свой frontmatter не трогаем: в заметках vault нет id/aliases,
      -- а шаблоны должны попадать в файл дословно ({{date}} и т.п.).
      frontmatter = { enabled = false },

      daily_notes = {
        folder = "00_Inbox",
        date_format = "YYYY-MM-DD",
        template = "tpl-dialy.md", -- ищется в templates.folder
        default_tags = {}, -- теги задаёт сам шаблон
        workdays_only = false, -- ежедневка доступна и в выходные
        start_of_week = 1,
      },
      templates = {
        folder = "99_System/Templates",
        date_format = "DD-MM-YYYY",
        time_format = "HH:mm",
      },
      attachments = { folder = "99_System/Attachments" },

      -- Мусор Syncthing и служебные каталоги Obsidian в поиск не берём.
      file = {
        ignore_filters = {
          ".obsidian/",
          ".stfolder/",
          ".stversions/",
          ".trash/",
          "*sync-conflict*",
        },
      },
    },
    keys = {
      { "<Leader>zo", "<cmd>Obsidian quick_switch<cr>", desc = "Заметка по имени" },
      { "<Leader>zn", "<cmd>Obsidian new<cr>", desc = "Новая заметка" },
      { "<Leader>zd", "<cmd>Obsidian today<cr>", desc = "Ежедневная заметка" },
      { "<Leader>zD", "<cmd>Obsidian dailies<cr>", desc = "Список ежедневок" },
      { "<Leader>zt", "<cmd>Obsidian tags<cr>", desc = "Теги vault" },
      { "<Leader>zb", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks заметки" },
      { "<Leader>zs", "<cmd>Obsidian search<cr>", desc = "Поиск по vault" },
      { "<Leader>zl", "<cmd>Obsidian links<cr>", desc = "Ссылки заметки" },
      { "<Leader>zr", "<cmd>Obsidian rename<cr>", desc = "Переименовать заметку" },
      { "<Leader>zp", "<cmd>Obsidian properties<cr>", desc = "Свойства (frontmatter)" },
      { "<Leader>zT", "<cmd>Obsidian template<cr>", desc = "Вставить шаблон" },
      { "<Leader>zx", "<cmd>Obsidian toggle_checkbox<cr>", desc = "Чекбокс" },
      { "<Leader>zm", "<cmd>RenderMarkdown toggle<cr>", desc = "Рендер markdown вкл/выкл" },
    },
  },

  -- Парсеры: latex нужен render-markdown для формул, markdown/markdown_inline —
  -- для самой разметки. Остальные языки AstroCore доставит сам (auto_install).
  {
    "AstroNvim/astrocore",
    opts = {
      treesitter = { ensure_installed = { "markdown", "markdown_inline", "latex" } },
    },
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    opts = {
      -- Формулы LaTeX: конвертер utftex или latex2text (пакет python3-pylatexenc)
      -- переводит их в юникод прямо в буфере. Без конвертера формулы видны как
      -- исходный LaTeX. Подробности — docs/obsidian.md.
      latex = { enabled = true },
      heading = { enabled = true },
      checkbox = { enabled = true },
      indent = { enabled = true },
    },
  },
}
