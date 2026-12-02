v1.9.0 — Daily Sway

The release where Sway stops being an experiment: it gets its own
launcher, terminal, menus, clipboard, recording and portals, while
BSPWM stays the working fallback. The second big theme is one set of
menu scripts for both sessions and a theme switch that does not touch
your stock GNOME when you do not want it.

## 🪟 Sway as the daily session

- `wofi` is the launcher and the menu backend in Sway; `rofi` stays in
  BSPWM and as the fallback. `foot` is the default terminal, `alacritty`
  remains for X11.
- Workspaces are pinned to outputs per host: the PC maps 1–9 to `DP-2`
  and 10 to `HDMI-A-4`, laptops get an empty map; the map is generated
  by `sway-session` before Sway starts.
- `sway-display` sets monitors, geometry and wallpapers; `swaylock` uses
  the same wallpapers.
- Clipboard history: `cliphist` + `wofi-clipboard`, 100 entries, images
  and long code blocks included.
- Screenshots and recordings land in the XDG folders (`~/Pictures/Screenshots`,
  `~/Videos/Screencasts`, respecting the locale). `sway-screenshot` keeps
  full/region/delayed/monitor/annotate; `sway-record` always uses
  `libx264` and reports every state — start, cancel, error code, stop.
- Portals: per-desktop portal configs, `ScreenCast`/`Screenshot` routed to
  `wlr`, and `session-cleanup` resets the generic portal and the session
  environment on logout, so switching sessions no longer breaks OBS or
  screen sharing.
- waybar: window title, rounded islands, tray icons at 16 px, disabled
  Bluetooth/Wi-Fi icons greyed out, workspace digits.

## 🧭 One menu set for both sessions

- `wifi`, `battery` and `powermenu` are one script each, with the menu
  backend as an argument: `wifi rofi` in BSPWM, `wifi wofi` in Sway.
- Battery details come from `upower`: charge, state, rate, health and
  time left, in one menu.
- Menus are sized to the number of items; rofi keeps a fixed height so
  empty rows do not show.
- `powermenu` chooses the lock screen and the session exit by the current
  desktop, not by the menu backend.
- `power-profile` takes the menu backend as an argument like the others:
  `power-profile rofi` in BSPWM, `power-profile wofi` in Sway. Picom and
  Polybar are restarted only if their processes are running, so Sway is
  unaffected.
- Polybar finally has a Bluetooth indicator (`custom/script`, because
  Polybar 3.7 has no `internal/bluetooth`): click to enable, right click
  to disable; `unblock-bt` clears an rfkill lock.
- Terminal aliases cover network, Bluetooth and power when no launcher
  is available (`net`, `wifi-list`, `wifi-connect`, `bt`, `pp`).

## 🎨 Theme

- `theme on|off|status`: links or unlinks `gtk-3.0`, `gtk-4.0`, `qt5ct`,
  `qt6ct` and `environment.d/90-qt.conf` as whole directories, backs real
  files up to `~/.dotfiles-backup-*`, and toggles the Flatpak overrides.
  `theme off` leaves stock Adwaita, which is what GNOME expects.
- Qt uses the KDE platform theme when Plasma is installed and falls back
  to qt6ct, so KF6 apps keep their palette; on Wayland Qt gets Adwaita
  window decorations.
- Terminals: Tokyo Night palettes for GNOME Terminal (a command, because
  dconf has no file) and Ptyxis (a palette file).
- `nmtui` is painted in the same palette; GIMP 3, CopyQ, btop, cava,
  Telegram and Midnight Commander keep their Tokyo Night themes.
- Telegram: dark theme, light Tokyo Night Day theme, and an `.attheme`
  for mobile.
- GNOME Shell: no user theme. The stock GNOME 48 shell is always dark;
  the theme covers GTK3/GTK4 and Qt only.

## 🧰 Utilities

- `scripts/install-lamp.sh` — Apache, MariaDB, PHP and phpMyAdmin on
  `localhost/phpmyadmin`, two database accounts, generated passwords in
  `~/.config/webstack/credentials`.
- `apt-fix` — repairs APT after 404 errors and can switch the Debian
  suite with one variable; `lock-image` — SDDM and KDE lock-screen
  wallpaper.
- `start-llm` is rewritten on llama.cpp: model slots (GGUF), ROCm/Vulkan,
  an OpenAI-compatible API and a WebUI, with `opencode` configured
  separately.
- `install-laravel.sh` and `install-node.sh`: PHP/Composer/Laravel and
  Node.js without sudo.

## 📚 Docs and checks

- Non-root docs moved to `docs/` and are readable with `rice-doc <name>`;
  `rice-help` lists every command and alias and can filter them.
- `rice-check` verifies symlinks, the commands referenced by the hotkey
  configs, `bash -n` syntax and README images.
- `AGENTS.md` is now a project map, and `TODO.md` keeps the cost
  verdicts: what pays off, what stays frozen, what to skip.

## ⚠️ Migration notes

- New packages are installed by `./scripts/install.sh` (and
  `./scripts/install-sway.sh` for Sway): `upower`, `bluez`, `pciutils`,
  `curl`, `libfuse2t64`, X11 utilities. The LAMP stack is separate:
  `./scripts/install-lamp.sh`.
- Removed commands: `wofi-wifi`, `wofi-battery`, `wofi-powermenu`,
  `wofi-power-profile`, `sway-switch`, `yacht`, `vllm-setup`. `volume`
  was renamed to `wpctl-volume`. Menu hotkeys now call `wifi rofi` /
  `wifi wofi` and friends — update custom keybindings.
- `sway-screenshot` has no `window` mode anymore; `Super + F2` is gone.
- `start-llm` no longer uses Ollama: models are GGUF files for llama.cpp.
- If the GTK/Qt configs were unlinked before, run `theme on`; if GNOME
  should stay stock, run `theme off`.

## 🚀 Update

```bash
cd ~/BSPWM-machineslego
git pull origin main
./scripts/link.sh
```

Then reload the session: `swaymsg reload` or `bspc wm -r`, and restart
waybar/mako after a config change.

The next release, v2.0.0, is reserved for cleanup and simplification —
no new features.

---

v1.9.0 — Sway на каждый день

Релиз, в котором Sway перестаёт быть экспериментом: у него свои
лаунчер, терминал, меню, буфер, запись и порталы, а BSPWM остаётся
рабочим запасным. Вторая большая тема — один набор меню на обе сессии
и переключатель темы, который не трогает стоковый GNOME, если он не
нужен.

## 🪟 Sway как основная сессия

- Лаунчер и меню в Sway — `wofi`; `rofi` остаётся в BSPWM и как
  запасной. Терминал по умолчанию — `foot`, `alacritty` остаётся для X11.
- Столы привязаны к выходам по hostname: на ПК 1–9 → `DP-2`, 10 →
  `HDMI-A-4`, ноутбукам достаётся пустая карта; карту генерирует
  `sway-session` до старта Sway.
- `sway-display` ставит мониторы, геометрию и обои; `swaylock` берёт те
  же обои.
- История буфера: `cliphist` + `wofi-clipboard`, 100 записей, картинки
  и длинные блоки кода включительно.
- Скриншоты и записи ложатся в системные каталоги
  (`~/Изображения/Screenshots`, `~/Видео/Screencasts` при русской
  локали). `sway-screenshot` умеет весь экран, область, задержку,
  монитор и пометки; `sway-record` всегда пишет `libx264` и сообщает
  каждое состояние — старт, отмену, код ошибки, остановку.
- Порталы: конфиги по десктопам, `ScreenCast`/`Screenshot` — на `wlr`,
  а `session-cleanup` сбрасывает generic-портал и окружение сессии при
  выходе, поэтому OBS и демонстрация экрана не ломаются при смене сессии.
- waybar: заголовок окна, скруглённые островки, иконки трея 16 px,
  выключенные Bluetooth/Wi-Fi серые, столы цифрами.

## 🧭 Один набор меню на обе сессии

- `wifi`, `battery` и `powermenu` — по одному скрипту, бэкенд меню
  передаётся аргументом: `wifi rofi` в BSPWM, `wifi wofi` в Sway.
- Детали батареи — из `upower`: заряд, статус, потребление, здоровье
  и время, в одном меню.
- Меню подстраивают высоту под число пунктов; в rofi фиксированная
  высота, чтобы не было пустых строк.
- `powermenu` выбирает блокировку и выход по текущему десктопу, а не по
  бэкенду меню.
- `power-profile` принимает бэкенд меню аргументом, как остальные:
  `power-profile rofi` в BSPWM, `power-profile wofi` в Sway. Picom и
  Polybar перезапускаются, только если их процессы запущены, поэтому
  Sway это не затрагивает.
- В Polybar появился индикатор Bluetooth (`custom/script`, в 3.7 нет
  `internal/bluetooth`): ЛКМ включает, ПКМ выключает; `unblock-bt`
  снимает rfkill-блокировку.
- Терминальные алиасы покрывают сеть, Bluetooth и питание, когда
  лаунчера нет (`net`, `wifi-list`, `wifi-connect`, `bt`, `pp`).

## 🎨 Тема

- `theme on|off|status`: линкует или убирает `gtk-3.0`, `gtk-4.0`,
  `qt5ct`, `qt6ct` и `environment.d/90-qt.conf` целиком, реальные файлы
  уносит в `~/.dotfiles-backup-*`, переключает Flatpak-override'ы.
  `theme off` оставляет стоковую Adwaita — то, что ждёт GNOME.
- Qt берёт платформенную тему `kde`, если установлена Plasma, иначе
  `qt6ct` — KF6-приложения не теряют палитру; на Wayland Qt получает
  рамки Adwaita.
- Терминалы: палитра Tokyo Night для GNOME Terminal (командой, потому
  что в dconf нет файла) и для Ptyxis (файлом).
- `nmtui` покрашен в ту же палитру; GIMP 3, CopyQ, btop, cava, Telegram
  и Midnight Commander сохраняют свои темы Tokyo Night.
- Telegram: тёмная тема, светлая Tokyo Night Day и `.attheme` для
  мобильной версии.
- GNOME Shell: пользовательской темы нет. Стоковый Shell в GNOME 48
  всегда тёмный; тема покрывает только GTK3/GTK4 и Qt.

## 🧰 Утилиты

- `scripts/install-lamp.sh` — Apache, MariaDB, PHP и phpMyAdmin на
  `localhost/phpmyadmin`, две учётки БД, сгенерированные пароли в
  `~/.config/webstack/credentials`.
- `apt-fix` — починка APT после 404 и смена ветки Debian одной
  переменной; `lock-image` — обои SDDM и экрана блокировки KDE.
- `start-llm` переписан на llama.cpp: слоты моделей (GGUF), ROCm/Vulkan,
  OpenAI-совместимый API и WebUI, `opencode` настраивается отдельно.
- `install-laravel.sh` и `install-node.sh`: PHP/Composer/Laravel и
  Node.js без sudo.

## 📚 Документация и проверки

- Документация вне root переехала в `docs/`, читается через
  `rice-doc <имя>`; `rice-help` печатает все команды и алиасы и умеет
  искать по ним.
- `rice-check` проверяет симлинки, команды из конфигов хоткеев,
  синтаксис `bash -n` и картинки README.
- `AGENTS.md` стал картой проекта, а `TODO.md` хранит выводы о цене:
  что окупается, что заморожено, что не делать.

## ⚠️ Что делать при обновлении

- Новые пакеты поставит `./scripts/install.sh` (а для Sway —
  `./scripts/install-sway.sh`): `upower`, `bluez`, `pciutils`, `curl`,
  `libfuse2t64`, утилиты X11. Веб-стек ставится отдельно:
  `./scripts/install-lamp.sh`.
- Удалены команды: `wofi-wifi`, `wofi-battery`, `wofi-powermenu`,
  `wofi-power-profile`, `sway-switch`, `yacht`, `vllm-setup`. `volume`
  переименован в `wpctl-volume`. Хоткеи меню теперь зовут `wifi rofi` /
  `wifi wofi` и так далее — поправь свои биндинги.
- У `sway-screenshot` больше нет режима `window`; `Super + F2` удалён.
- `start-llm` больше не использует Ollama: модели — GGUF для llama.cpp.
- Если GTK/Qt-конфиги были отлинкованы, верни их `theme on`; если GNOME
  должен остаться стоковым — `theme off`.

## 🚀 Обновление

```bash
cd ~/BSPWM-machineslego
git pull origin main
./scripts/link.sh
```

Затем перезагрузи сессию: `swaymsg reload` или `bspc wm -r`, а waybar
и mako перезапусти после правки конфигов.

Следующий релиз, v2.0.0, — про уборку и упрощение, без новых функций.
