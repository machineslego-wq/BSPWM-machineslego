# AGENTS.md

**Что это.** Личные дотфайлы для Debian 13: **Sway/Wayland** — основная сессия, **BSPWM/X11** — рабочая запасная. Тема одна — Tokyo Night. Проект не универсальный: hostname, мониторы, Wi-Fi и пути заточены под мои машины.

**Агенту.** `~/.config/*`, `~/.local/bin/*` и домашние файлы — симлинки в репозиторий, правка сразу меняет систему. `install.sh`, `unlink.sh`, `system.sh` без явной просьбы не запускать. Ветка одна — `main`; тег и `git push` — только по просьбе.

## Карта

| Путь | Что это |
|---|---|
| `.config/<pkg>/` | конфиг приложения, симлинк `~/.config/<pkg>` |
| `.local/bin/<cmd>` | команда в PATH, симлинк `~/.local/bin/<cmd>` |
| `.local/share/mc/skins/*.ini` | скин Midnight Commander |
| `.bashrc`, `.vimrc`, `.xinitrc`, `.xprofile`, `.Xresources` | домашние файлы |
| `scripts/` | `install.sh`, `link.sh`, `unlink.sh`, `system.sh`, `software.sh`, `install-*` |
| `docs/` | инструкции (`rice-doc <имя>`) |
| `wallpapers/`, `screenshots/`, `themes/` | обои, превью README, темы Telegram |
| `TODO.md` | блокнот: планы, «Отвергнуто», ограничения |
| `RELEASE.md` | заметки к текущему релизу |

Пакеты — строками в `install.sh` и `software.sh`, отдельных `requirements/` нет.

## Линковка и группы

- `scripts/link.sh [common|bspwm|sway|all]`: `common` — шелл, редакторы, приложения, GTK; `bspwm`/`sway` добавляют конфиги своей сессии. Команды `.local/bin` и скины MC линкуются всегда.
- `~/.local/share/dotfiles` — стабильный симлинк на корень репозитория; обои не зависят от имени каталога.
- `scripts/unlink.sh` проходит по `$HOME` и снимает только ссылки внутрь репозитория; реальные файлы не трогает.
- `scripts/install.sh --common|--bspwm|--sway`: сначала `link.sh <группа>`, потом одна команда `sudo apt install`, затем `system.sh`. `--sway` дополнительно добавляет группу `input`; сессии ставятся через `install-session.sh --sway|--bspwm|--both`.

## Правила

- **Стоковый модуль вместо скрипта.** Скрипт — только по требованию и сразу завершается. Без фоновых циклов и мёртвого кода.
- **Цена фичи:** меньше 2 часов и в руки каждый день — делать сразу; больше 5 часов и не экономит клики каждый день — не делать.
- **Персонализацию не обобщать молча:** hostname, имена мониторов, Wi-Fi интерфейсы, пути к обоям.
- **Палитра фиксирована:** Tokyo Night, системный акцент — синий `#7aa2f7`; оранжевый `#ff9e64` в Telegram/Obsidian — осознанный контраст. Не заменять на сток без просьбы.
- Новая команда — `.local/bin/<имя>` без расширения, с шебангом и `chmod +x`; **третья строка** — описание для `rice-help`. Документация — `docs/*.md`, `*.md` в `.local/bin` не держим.
- `README.md` и `README.ru.md` обновляются одновременно. Документация на русском, `RELEASE.md` — только текущий релиз.
- Не трогать: чужие `~/.local/bin` (`nvim`, `tree-sitter`, `zed`), сгенерированное Fish/Tide, `~/.dotfiles-backup-*`, истории и логи.
- **`start-llm` и `start-comfy` не трогать** без явного вопроса и разрешения владельца (включая `docs/start-llm.md`).
- `.gitignore` — whitelist: новый файл в корне не попадёт в git без явного исключения.

## Заморожено

- GTK/Qt: только `settings.ini` с `Adwaita-dark`; своего CSS и палитр нет.
- Polybar не наращивать модулями; Picom — только база (radius 15, тени, fading), без пер-апп анимаций.
- Статические конфиги `rofi`, `wofi`, `dunst`, `mako`, `kitty`, `foot`, `alacritty`, `newt`, `swappy`, `swaylock` — не трогать без причины.
- `cava`, `btop`, `copyq` (локально), `local/share/mc`, `themes/telegram` — дешёвые данные, не код.
- Палитра дублируется в 16 компонентах осознанно: генератор отвергнут.

## BSPWM / X11

- `sxhkdrc`: команда под хоткеем — 4 пробела (не табы), комментарии отдельной строкой, brace-раскладка работает.
- Picom: унарный минус не парсится — писать `"0 - window-height"`. `corner-radius 15`; в `picom-eco.conf` тени, fading и анимации выключены.
- Polybar: `internal/*` где есть. Bluetooth в BSPWM — `blueman-applet` (трей, настройка устройств); своего модуля и скрипта нет. В Sway — стоковый модуль waybar. `launch.sh` экспортирует `POLYBAR_BAT`, `POLYBAR_AC`, `POLYBAR_BACKLIGHT`.
- Rofi: размеры в `em`, `fixed-height: true`; число строк передаётся по числу пунктов.
- Хоткей-хелперы — `.config/sxhkd/scripts/`; команды в конфигах — по короткому имени (PATH даёт `bspwm-session`).
- `bspwm-session` — единая обёртка запуска для startx и LightDM/GDM3/SDDM: PATH, XDG-переменные, Qt/GTK, курсор, меню KDE, `xrdb`, импорт в systemd/dbus. `~/.xinitrc` только вызывает её, `~/.xprofile` — пустая заглушка.
- `session-restart` перезапускает sxhkd, polybar, picom, dunst, xss-lock, lxpolkit, copyq, blueman-applet и делает `bspc wm -r`.

## Sway

- **Все `bindsym` — с `--to-code`.** Раскладка `us,ru` + `grp:caps_toggle`; тачпад — `tap`, `dwt`, `natural_scroll`.
- `sway-session` — обёртка запуска: PATH, окружение, курсор Bibata 24, Qt/GTK, карта столов в `~/.cache/sway/workspaces.conf`; `sway-display` — мониторы и обои; `swaylock` — цвета без `#`.
- Автозапуск с `pgrep`-стражем; `swayidle` 10 минут и `before-sleep` → `swaylock -f`; `cliphist` под таким же стражем.
- **Порталы:** `portals.conf` — `default=gtk`, `ScreenCast`/`Screenshot` → `wlr`; `gnome-portals.conf` и `kde-portals.conf` нужны для своих сессий, **не удалять**.
- Waybar: палитра через `@define-color`, один плейсхолдер в формате, `keyboard-state` требует группу `input`.
- Wofi: видимый фон — `#outer-box`; `dynamic_lines=false`; markup выключен, кроме шпаргалки.
- Mako: `on-button-left=dismiss`; OSD громкости — через `category`/`progress-color`; foot — терминал Sway, alacritty — X11 (Wayland тоже умеет нативно); `config/kitty` лежит запасным и не используется (на Celeron N4120 старт ~1,6 с).

## Терминалы

Замеры на `travelmate` (Celeron N4120, 4 ГБ, Wayland) — самой слабой машине.
Старт — медиана 7 запусков `терминал -e /bin/true` (exec → выход); RSS —
медиана 3 замеров через 3 с после `-e sleep`, сумма по дереву процессов.
`DISPLAY` убран, чтобы всё шло через Wayland. foot — CPU-рендер, остальные — GPU.

| Терминал | Версия | Старт | RSS | Установлено | Сессии | Фичи |
|---|---:|---:|---:|---:|---|---|
| foot | 1.21.0 | 85 мс | 20 МиБ | 0,7 МиБ | Wayland | sixel; без вкладок/сплитов/лигатур |
| rio | 0.5.32* | 177 мс | 79 МиБ | 23 МиБ | Wayland **или** X11 | вкладки, сплиты, sixel, kitty graphics, iTerm2 |
| alacritty | 0.15.1 | 225 мс | 96 МиБ | 8,7 МиБ | Wayland + X11 | без вкладок/сплитов/картинок/лигатур |
| ghostty | 1.4.0* | 1480 мс | 172 МиБ | 35 МиБ | Wayland + X11 | вкладки, сплиты, лигатуры, kitty graphics |
| kitty | 0.41.1 | 1618 мс | 144 МиБ | 22,5 МиБ | Wayland + X11 | вкладки, сплиты, лигатуры, kitty graphics |

\* В Debian 13 нет. Rio — wayland-.deb с GitHub; на X11 не запускается, для
BSPWM нужна отдельная x11-сборка. Ghostty — community-.deb для trixie: в
зависимостях нет `libgtk4-layer-shell0`, просит неверсионированный
`libgtk4-layer-shell.so`, «из коробки» не стартует. Ghostty из AppImage:
1785 мс / 123 МиБ.

**Вывод.** Универсального (одна сборка Wayland + X11), лёгкого и
kitty-подобного терминала в trixie нет. Rio — лучший в классе kitty по
скорости и весу, но не универсален по сборке и не пакетирован. Ghostty
универсален, но на Celeron 1,5 с и 172 МиБ — не легче kitty. Практично без
сторонних пакетов: foot в Sway, alacritty в X11, вкладки/сплиты — tmux,
картинки yazi — sixel в foot; kitty — только ради её протоколов/лигатур.
Ptyxis/BlackBox (VTE) и Konsole (Qt) в trixie универсальны, но это не
GPU-класс kitty; замеров не делал. Дефолты пока не меняются.

## GTK, Qt, Flatpak

- `link.sh` выставляет `gtk-theme=Adwaita-dark`, `color-scheme=prefer-dark`, курсор Bibata 24.
- Qt следует за GTK через `QT_QPA_PLATFORMTHEME=gtk3`; Flatpak получает read-only доступ к `gtk-3.0`/`gtk-4.0` и тот же `QT_QPA_PLATFORMTHEME`.

## Система и приложения

- `system.sh`: тачпад, drop-in NetworkManager `managed=true`, сон по крышке; `/etc/network/interfaces` не трогает.
- Аудио — PipeWire + WirePlumber, громкость — `wpctl`.
- CopyQ — локальный, в репозиторий не входит; `cava`, `btop`, `easyeffects` — конфиги в репозитории.
- LAMP, Laravel и Node — отдельные `scripts/install-*.sh`, не часть `install.sh`.

## Проверка

| Что | Как |
|---|---|
| Синтаксис | `bash -n <файл>` |
| Sway | `sway -C -c .config/sway/config` |
| Mako / Foot | `timeout 3 dbus-run-session -- mako --config .config/mako/config`; `foot -C -c .config/foot/foot.ini` |
| Линковка | `tmp=$(mktemp -d); HOME=$tmp ./scripts/link.sh; HOME=$tmp ./scripts/unlink.sh` |
| Git | `git status` чистый, без бэкапов и мусора |

## Устройства и персонализация

- `lamer-deb` — ПК: `DP-2` справа, повёрнутый `HDMI-A-4` слева; `lx15pro-deb` — ноутбук; TravelMate — hostname снять на месте. X11: `DisplayPort-1` / `HDMI-A-3`.
- Hostname-ветки только в `.config/bspwm/bspwmrc`, `.local/bin/sway-session`, `.local/bin/sway-display`; в конфигах Sway условий нет.
- Обои — `~/.local/share/dotfiles/wallpapers/`; выборщика нет и не будет.
