# v2.0.0 — Clean Slate

The cleanup release promised after v1.9.0. The repo now mirrors `$HOME`
one-to-one, the installer is a single `apt` command, and everything that
did not earn its maintenance cost is gone: the `theme` switch, `rice-check`,
`requirements/`, `system/`, the Quickshell experiment, the CopyQ config and
the custom GTK/Qt palettes. The sessions, menus and the
Tokyo Night palette themselves stay.

## 🧹 Repository layout

- `config/<pkg>/`, `local/bin/<cmd>` and the home files (`.bashrc`,
  `.vimrc`, `.xinitrc`, `.xprofile`, `.Xresources`) live at the repo root.
  The repo directories are spelled without a leading dot so nvim and yazi
  see them; `link.sh` maps them to `~/.config` and `~/.local`.
- `link.sh [common|bspwm|sway|all]` links a group; `all` is exactly
  `common + bspwm + sway`, so local directories (`GIMP`, `copyq`, `qt6ct`)
  are never touched. Broken links to removed commands are pruned from
  `~/.local/bin`.
- `unlink.sh` now removes application entries and icons too, not only
  configs and commands. Real files are still left alone.
- `~/.local/share/dotfiles` remains the stable path to the repo, so
  wallpapers do not care what the clone directory is called.
- Package lists live as strings in `install.sh` and `software.sh`;
  `requirements/` and `system/` are gone. `system.sh` writes the `/etc`
  drop-ins directly.
- The `newt` palette is linked in `common` again (nmtui/whiptail), and
  the empty `feh` theme file is gone.
- `./dotfiles-manager.sh` is the interactive front door: a DOTFILES banner,
  numbered actions and a separate menu for the optional installers.
- `migrate`, `kde-migrate` and the `roi` docs are gone. The small
  `scripts/migrate.sh` replaces the old migration helper: it fixes live
  symlinks and returns local `GIMP`/`qt6ct` data to `~/.config`.
  `apt-fix` can switch the Debian suite instead.

## 🖥 Sessions and startup

- `bspwm-session` and `sway-session` are the single entry points for
  `startx`, LightDM, GDM3 and SDDM: PATH, XDG variables, Qt/GTK, cursor,
  the KDE menu prefix and the systemd/dbus environment.
- `install-session.sh --sway|--bspwm|--both` writes both `.desktop`
  files; `--dry-run` and `--remove` work without linking the commands
  first.
- The Sway workspace map stays host-specific: 1–9 on `DP-2`, 10 on the
  rotated `HDMI-A-4`; laptops get all ten workspaces on one output.
- BSPWM gets Bluetooth through `blueman-applet` in the tray. The
  Polybar Bluetooth module, `bluetooth` and `unblock-bt` are gone.

## 📦 Installers

- `install-yazi.sh` — Yazi and its preview/search stack, both the apt
  repo and the Debian `fdfind` → `fd` link.
- `install-wine.sh` — Wine 32/64-bit, winetricks, or Steam/Proton with
  `--steam`; dry-run and yes modes.
- `install-zram.sh` — zram swap presets for the PC, the laptop and the
  Celeron netbook.
- `install-cockpit.sh` — Cockpit web panel with LAN addresses and a
  `--remove` mode.
- `install-printer.sh` — HP LaserJet MFP M28a over IPP-over-USB, print
  and scan, plus `--status`, `--scan-test` and `--remove`.
- `install-npm.sh` — global Prettier and OpenCode on top of
  `install-node.sh`.
- `a2host` replaces `vhost-add` and `vhost-remove` with one command:
  `add`, `remove`, `list`.

## 🛠 Daily tools

- **Yazi** replaces ranger: async previews, Markdown/PDF/video previews,
  `feh` for images, `nsxiv -a` for GIFs, `wine-exe` for `.exe`, mpv/VLC
  for video, a desktop entry and an icon.
- **Neovim** moved to AstroNvim v7 with Obsidian notes (`obsidian.nvim`),
  Prettier for XML/TOML/PHP and clang-format for C/C++.
- **Terminals:** foot is the Sway terminal, alacritty stays in X11;
  kitty is kept as a spare config and is not the default.
- `start-llm` can expose its WebUI and API to the local network.
- Menus keep one backend argument: `wifi`, `battery`, `powermenu`,
  `power-profile`, `clipboard`, `sway-cheatsheet` all take `rofi` or
  `wofi`. Clipboard history is now one command instead of the
  `rofi-clipboard`/`wofi-clipboard` pair.

## 🎨 Theme and panels

- GTK and Qt are stock `Adwaita-dark` with `color-scheme=prefer-dark`.
  There is no `theme on/off/status` command, no GTK CSS and no Qt palettes
  in the repo.
- Telegram themes are rebuilt with blue accents, blue read counters and
  wallpapers embedded in both the Android `.attheme` and the Desktop
  `.tdesktop-theme` archives.
- waybar and Polybar got compact power-profile icons, a network icon
  without the interface name, icon-only Bluetooth with a disabled mark,
  hidden Caps/Num indicators and the right-side order from waybar.
- Bash uses the minimal prompt without Nerd Font backgrounds by default;
  the full git prompt remains a preset.

## ⚠️ Migration

- The old layouts (`config/` + `home/` + `local/`, then `.config/` +
  `.local/`) are gone. On those machines run `git pull` and then
  `./scripts/migrate.sh`: it removes old links, returns local
  `GIMP`/`qt6ct` data to `~/.config` and relinks the current structure.
  `--dry-run` shows the plan first.
- `./scripts/install-sway.sh` was replaced by
  `./scripts/additional/install-session.sh --sway`. `./scripts/install.sh --sway`
  still does the full install.
- Removed commands: `theme`, `rice-check`, `migrate`, `kde-migrate`,
  `vhost-add`, `vhost-remove`, `bluetooth`, `unblock-bt`,
  `rofi-clipboard`, `wofi-clipboard`.
- `wpctl-volume` keeps its name; use `clipboard wofi` (or `clipboard rofi`)
  for the history; use `a2host` for Apache vhosts.
- Update custom keybindings that still call the old clipboard commands.
  BSPWM keeps CopyQ; `clipboard` is a Wayland command.
- If a GTK/Qt directory was previously linked with `theme off`, it is
  stock now; run `link.sh` to set the theme, colour scheme and cursor
  through `gsettings`.

## 🚀 Update

```bash
cd ~/BSPWM-machineslego
git pull origin main
./scripts/migrate.sh          # old layout; on a fresh clone use link.sh all
```

Then reload the session: `swaymsg reload` or `bspc wm -r`, and restart
waybar/mako after a config change. For a new machine use
`./scripts/install.sh --sway` or `--bspwm`.

---

# v2.0.0 — Чистый лист

Релиз-уборка, обещанный после v1.9.0. Репозиторий теперь один в один
повторяет `$HOME`, установщик — одна команда `apt`, а всё, что не
окупало поддержку, удалено: переключатель `theme`, `rice-check`,
`requirements/`, `system/`, эксперимент с Quickshell, конфиг CopyQ и
свои палитры GTK/Qt. Сессии, меню и сама палитра Tokyo
Night остаются.

## 🧹 Структура репозитория

- `config/<pkg>/`, `local/bin/<cmd>` и домашние файлы (`.bashrc`,
  `.vimrc`, `.xinitrc`, `.xprofile`, `.Xresources`) лежат в корне.
  Каталоги репозитория — без точки, чтобы nvim и yazi их видели;
  `link.sh` раскладывает их в `~/.config` и `~/.local`.
- `link.sh [common|bspwm|sway|all]` линкует группу; `all` — это ровно
  `common + bspwm + sway`, поэтому локальные каталоги (`GIMP`, `copyq`,
  `qt6ct`) не трогаются. Битые ссылки на удалённые команды вычищаются
  из `~/.local/bin`.
- `unlink.sh` теперь снимает и ярлыки приложений с иконками, а не
  только конфиги и команды. Реальные файлы по-прежнему не трогает.
- `~/.local/share/dotfiles` остаётся стабильным путём к репозиторию:
  обоям всё равно, как называется каталог клона.
- Списки пакетов — строки в `install.sh` и `software.sh`; `requirements/`
  и `system/` удалены. `system.sh` пишет drop-in'ы в `/etc` напрямую.
- Палитра `newt` снова линкуется в `common` (nmtui/whiptail), а пустой
  файл темы `feh` удалён.
- `./dotfiles-manager.sh` — интерактивный вход: баннер DOTFILES, пункты по
  номерам и отдельное меню дополнительных установщиков.
- `migrate`, `kde-migrate` и доки `roi` удалены. Небольшой
  `scripts/migrate.sh` заменяет старый помощник миграции: чинит живые
  симлинки и возвращает локальные `GIMP`/`qt6ct` в `~/.config`.
  Ветку Debian теперь переключает `apt-fix`.

## 🖥 Сессии и запуск

- `bspwm-session` и `sway-session` — единая точка входа для `startx`,
  LightDM, GDM3 и SDDM: PATH, XDG-переменные, Qt/GTK, курсор, префикс
  меню KDE и окружение systemd/dbus.
- `install-session.sh --sway|--bspwm|--both` пишет оба `.desktop`;
  `--dry-run` и `--remove` работают, даже если команды ещё не слинкованы.
- Карта столов Sway остаётся привязанной к машине: 1–9 на `DP-2`,
  10 на повёрнутом `HDMI-A-4`; ноутбуки получают все десять на одном
  выходе.
- Bluetooth в BSPWM — `blueman-applet` в трее. Модуль Polybar,
  `bluetooth` и `unblock-bt` удалены.

## 📦 Установщики

- `install-yazi.sh` — Yazi и стек превью/поиска, apt-репозиторий и
  ссылка Debian `fdfind` → `fd`.
- `install-wine.sh` — Wine 32/64 бита, winetricks или Steam/Proton
  флагом `--steam`; есть dry-run и `--yes`.
- `install-zram.sh` — пресеты zram-свопа для ПК, ноутбука и нетбука
  на Celeron.
- `install-cockpit.sh` — веб-панель Cockpit с LAN-адресами и `--remove`.
- `install-printer.sh` — HP LaserJet MFP M28a через IPP-over-USB,
  печать и сканирование, плюс `--status`, `--scan-test` и `--remove`.
- `install-npm.sh` — глобальные Prettier и OpenCode поверх
  `install-node.sh`.
- `a2host` заменяет `vhost-add` и `vhost-remove` одной командой:
  `add`, `remove`, `list`.

## 🛠 Повседневные инструменты

- **Yazi** вместо ranger: асинхронные превью, Markdown/PDF/видео,
  `feh` для картинок, `nsxiv -a` для GIF, `wine-exe` для `.exe`,
  mpv/VLC для видео, ярлык и иконка в меню приложений.
- **Neovim** переехал на AstroNvim v7 с заметками Obsidian
  (`obsidian.nvim`), Prettier для XML/TOML/PHP и clang-format для C/C++.
- **Терминалы:** foot — терминал Sway, alacritty остаётся в X11;
  kitty лежит запасным конфигом и по умолчанию не используется.
- `start-llm` умеет отдавать WebUI и API в локальную сеть.
- Меню сохраняют бэкенд аргументом: `wifi`, `battery`, `powermenu`,
  `power-profile`, `clipboard`, `sway-cheatsheet` принимают `rofi` или
  `wofi`. История буфера — теперь одна команда вместо пары
  `rofi-clipboard`/`wofi-clipboard`.

## 🎨 Тема и панели

- GTK и Qt — стоковые `Adwaita-dark` с `color-scheme=prefer-dark`.
  Команды `theme on/off/status`, GTK CSS и палитр Qt в репозитории нет.
- Темы Telegram пересобраны: синий акцент, синие счётчики прочитанного,
  обои вшиты и в Android `.attheme`, и в Desktop `.tdesktop-theme`.
- waybar и Polybar получили компактные значки профилей питания, иконку
  сети без имени интерфейса, Bluetooth только иконками с пометкой
  disabled, скрытые индикаторы Caps/Num и порядок справа как в waybar.
- Bash по умолчанию использует минимальный промпт без фонов Nerd Font;
  полный git-промпт остался пресетом.

## ⚠️ Что делать при обновлении

- Старые раскладки (`config/` + `home/` + `local/`, затем `.config/` +
  `.local/`) удалены. На таких машинах запусти `git pull`, а затем
  `./scripts/migrate.sh`: он снимает старые ссылки, возвращает
  локальные `GIMP`/`qt6ct` в `~/.config` и линкует текущую структуру.
  `--dry-run` покажет план.
- `./scripts/install-sway.sh` заменён на
  `./scripts/additional/install-session.sh --sway`. Полную установку по-прежнему
  делает `./scripts/install.sh --sway`.
- Удалены команды: `theme`, `rice-check`, `migrate`, `kde-migrate`,
  `vhost-add`, `vhost-remove`, `bluetooth`, `unblock-bt`,
  `rofi-clipboard`, `wofi-clipboard`.
- Что изменилось в именах: громкость — `wpctl-volume`; история буфера —
  `clipboard wofi` (или `clipboard rofi`); виртуальные хосты Apache —
  `a2host`.
- Поправь свои биндинги, если они зовут старые команды истории буфера.
  В BSPWM остаётся CopyQ; `clipboard` — команда Wayland.
- Если каталоги GTK/Qt были отлинкованы через `theme off`, теперь там
  сток; запусти `link.sh`, чтобы выставить тему, `color-scheme` и
  курсор через `gsettings`.

## 🚀 Обновление

```bash
cd ~/BSPWM-machineslego
git pull origin main
./scripts/migrate.sh          # старая раскладка; на чистом клоне link.sh all
```

Затем перезагрузи сессию: `swaymsg reload` или `bspc wm -r`, а waybar
и mako перезапусти после правки конфигов. Для новой машины —
`./scripts/install.sh --sway` или `--bspwm`.
