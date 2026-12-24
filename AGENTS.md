# AGENTS.md

**Что это.** Личные дотфайлы для Debian 13: **BSPWM/X11** — основная сессия, **Sway/Wayland** — запасная. Sway хорош, но требует слишком много костылей, поэтому его стоит вынести в отдельные дотфайлы. Тема одна — Tokyo Night. Проект не универсальный: hostname, мониторы, Wi-Fi и пути заточены под мои машины.

**Агенту.** `~/.config/*`, `~/.local/bin/*` и домашние файлы — симлинки в репозиторий, правка сразу меняет систему. `install.sh`, `unlink.sh`, `system.sh` без явной просьбы не запускать. Ветка одна — `main`; тег и `git push` — только по просьбе.

## Карта

| Путь | Что это |
|---|---|
| `config/<pkg>/` | конфиг приложения, симлинк `~/.config/<pkg>` |
| `local/bin/<cmd>` | команда в PATH, симлинк `~/.local/bin/<cmd>` |
| `local/share/mc/skins/*.ini` | скин Midnight Commander |
| `.bashrc`, `.vimrc`, `.xinitrc`, `.xprofile`, `.Xresources` | домашние файлы |
| `dotfiles-manager.sh` | интерактивное меню: линковка, установка, миграция |
| `scripts/` | `install.sh`, `link.sh`, `unlink.sh`, `migrate.sh`, `system.sh`, `software.sh`; `additional/install-*` |
| `docs/` | инструкции |
| `wallpapers/`, `screenshots/`, `themes/` | обои, превью README, темы Telegram |
| `TODO.md` | блокнот: планы, «Отвергнуто», ограничения |
| `RELEASE.md` | заметки к текущему релизу |

Пакеты — строками в `install.sh` и `software.sh`, отдельных `requirements/` нет.

## Линковка и группы

- Каталоги в репозитории — без точки: `config/`, `local/`. Так nvim и yazi видят их без скрытых путей, а `link.sh` раскладывает в `~/.config` и `~/.local`.
- `scripts/link.sh`: без аргументов линкует всё из `config/`, `local/` и домашние файлы; у `GIMP`/`copyq` — только темы, профили остаются локальными.
- `~/.local/share/dotfiles` — стабильный симлинк на корень репозитория; обои не зависят от имени каталога.
- `scripts/unlink.sh` проходит по `$HOME` и снимает только ссылки внутрь репозитория; реальные файлы не трогает.
- `scripts/migrate.sh` — переход со старых раскладок (`config/`+`home/`+`local/` и `.config/`+`.local/`): переносит игнорируемые файлы из `.config/` в `config/` (включая `fish_variables`/Tide, `functions`, `completions`, GIMP, cava), снимает старые ссылки, возвращает локальные `GIMP`/`copyq` в `~/.config`, затем зовёт `unlink.sh` и `link.sh`. Если в новом `fish_variables` нет `tide_*`, старый файл восстанавливается.
- `scripts/install.sh --common|--bspwm|--sway`: сначала `link.sh` (все конфиги), потом одна команда `sudo apt install`; флаг выбирает набор пакетов. Для `--bspwm`/`--sway` — `system.sh` и сессия через `additional/install-session.sh`; `--sway` добавляет группу `input`.
- `link.sh` линкует все `config/*`, `local/bin/*`, `local/share/*` и домашние файлы; битые ссылки на удалённое из `~/.config`/`~/.local/bin` чистятся. У `GIMP`/`copyq` линкуются только темы, чтобы не заменить локальные профили.

## Правила

- **Стоковый модуль вместо скрипта.** Скрипт — только по требованию и сразу завершается. Без фоновых циклов и мёртвого кода.
- **Цена фичи:** меньше 2 часов и в руки каждый день — делать сразу; больше 5 часов и не экономит клики каждый день — не делать.
- **Персонализацию не обобщать молча:** hostname, имена мониторов, Wi-Fi интерфейсы, пути к обоям.
- **Палитра фиксирована:** Tokyo Night, системный акцент — синий `#7aa2f7`; оранжевый `#ff9e64` в Obsidian — осознанный контраст. Не заменять на сток без просьбы.
- Новая команда — `local/bin/<имя>` без расширения, с шебангом и `chmod +x`; документация — `docs/*.md`, `*.md` в `local/bin` не держим.
- `README.md` и `README.ru.md` обновляются одновременно. Документация на русском, `RELEASE.md` — только текущий релиз.
- Не трогать: чужие `~/.local/bin` (`nvim`, `tree-sitter`, `zed`), сгенерированное Fish/Tide, `~/.dotfiles-backup-*`, истории и логи.
- **`start-llm` и `start-comfy` не трогать** без явного вопроса и разрешения владельца (включая `docs/start-llm.md`).
- `.gitignore` — whitelist: новый файл в корне не попадёт в git без явного исключения.

## Заморожено

- GTK: `gtk-3.0/gtk.css` и `gtk-4.0/gtk.css` (Tokyo Night поверх `Adwaita-dark`); Qt5ct/Qt6ct, GIMP и CopyQ — только темы/конфиги в `config/`.
- Polybar не наращивать модулями; Picom — только база (radius 15, тени, fading), без пер-апп анимаций.
- Статические конфиги `rofi`, `wofi`, `dunst`, `mako`, `kitty`, `foot`, `alacritty`, `newt`, `swaylock` — не трогать без причины.
- `cava`, `btop`, `copyq` (профиль локальный, тема в git), `local/share/mc`, `themes/telegram` — дешёвые данные, не код.
- Палитра дублируется в 16 компонентах осознанно: генератор отвергнут.

## BSPWM / X11

- `sxhkdrc`: команда под хоткеем — 4 пробела (не табы), комментарии отдельной строкой, brace-раскладка работает.
- Picom: унарный минус не парсится — писать `"0 - window-height"`. `corner-radius 15`; в `picom-eco.conf` тени, fading и анимации выключены.
- Polybar: `internal/*` где есть. В BSPWM в трее — `blueman-applet` (Bluetooth) и `nm-applet` (Wi-Fi/NetworkManager); своих модулей и скриптов для них нет. В Sway — стоковые модули waybar. `launch.sh` экспортирует `POLYBAR_BAT`, `POLYBAR_AC`, `POLYBAR_BACKLIGHT`. Яркость — стоковый `internal/backlight` (`use-actual-brightness = false`, `poll-interval = 1` из-за `scale=non-linear` на backports-ядре 7.3.x).
- Rofi: размеры в `em`, `fixed-height: true`; число строк передаётся по числу пунктов.
- Команды в `sxhkdrc` — прямо в конфиге, без папки со скриптами; по короткому имени (PATH даёт `bspwm-session`).
- `bspwm-session` — единая обёртка запуска для startx и LightDM/GDM3/SDDM: PATH, XDG-переменные, Qt/GTK, курсор, меню KDE, `xrdb`, импорт в systemd/dbus. `~/.xinitrc` только вызывает её, `~/.xprofile` — пустая заглушка.
- `session-restart` перезапускает sxhkd, polybar, picom, dunst, xss-lock, lxpolkit, copyq, blueman-applet, nm-applet и делает `bspc wm -r`.

## Sway

- **Запасная сессия:** хорош, но костылей слишком много (композитор без скруглений/анимаций, порталы, отдельные обходы для Wayland) — цель вынести Sway в отдельные дотфайлы, в этом репозитории основа BSPWM.
- **Все `bindsym` — с `--to-code`.** Раскладка `us,ru` + `grp:caps_toggle`; тачпад — `tap`, `dwt`, `natural_scroll`.
- `sway-session` — обёртка запуска: PATH, окружение, курсор Bibata 24, Qt/GTK, карта столов в `~/.cache/sway/workspaces.conf`; `sway-display` — мониторы и обои; `swaylock` — цвета без `#`.
- Автозапуск с `pgrep`-стражем; `swayidle` 10 минут и `before-sleep` → `swaylock -f`; `cliphist` под таким же стражем.
- **Порталы:** `portals.conf` — `default=gtk`, `ScreenCast`/`Screenshot` → `wlr`; `gnome-portals.conf` и `kde-portals.conf` нужны для своих сессий, **не удалять**.
- Waybar: палитра через `@define-color`, один плейсхолдер в формате, `keyboard-state` требует группу `input`.
- Wofi: видимый фон — `#outer-box`; `dynamic_lines=false`; markup выключен, кроме шпаргалки.
- Mako: `on-button-left=dismiss`; foot — терминал Sway, alacritty — X11; kitty — второй терминал (`Super+Alt+Return`, `--single-instance`) для nvim/yazi с картинками (на Celeron N4120 старт ~1,6 с, поэтому не дефолт).

## Терминалы

Замеры на `travelmate` (Celeron N4120, 4 ГБ, Wayland): медиана 7 запусков
`терминал -e /bin/true` (exec → выход), RSS — через 3 с после `-e sleep`,
сумма по дереву процессов; `DISPLAY` убран. foot — CPU-рендер, остальные — GPU.

| Терминал | Версия | Старт | RSS | Установлено | Сессии | Фичи |
|---|---:|---:|---:|---:|---|---|
| foot | 1.21.0 | 85 мс | 20 МиБ | 0,7 МиБ | Wayland | sixel; без вкладок/сплитов/лигатур |
| rio | 0.5.32* | 177 мс | 79 МиБ | 23 МиБ | Wayland **или** X11 | вкладки, сплиты, sixel, kitty graphics, iTerm2 |
| alacritty | 0.15.1 | 225 мс | 96 МиБ | 8,7 МиБ | Wayland + X11 | без вкладок/сплитов/картинок/лигатур |
| ghostty | 1.4.0* | 1480 мс | 172 МиБ | 35 МиБ | Wayland + X11 | вкладки, сплиты, лигатуры, kitty graphics |
| kitty | 0.41.1 | 1618 мс | 144 МиБ | 22,5 МиБ | Wayland + X11 | вкладки, сплиты, лигатуры, kitty graphics |

\* В Debian 13 нет: rio — wayland-.deb с GitHub (для X11 отдельная сборка),
ghostty — community-.deb для trixie. Ghostty из AppImage: 1785 мс / 123 МиБ.

## GTK, Qt, Flatpak

- `config/gtk-3.0/gtk.css` — Tokyo Night поверх `Adwaita-dark`; `config/gtk-4.0/gtk.css` — переменные libadwaita. `link.sh` выставляет `gtk-theme=Adwaita-dark`, `color-scheme=prefer-dark`, курсор Bibata 24.
- Конфиги `qt5ct`/`qt6ct` с палитрой `colors/tokyo-night.conf` лежат в репозитории; сессии BSPWM/Sway ставят `QT_QPA_PLATFORMTHEME=kde` при установленной Plasma, иначе `qt6ct`. Flatpak получает read-only доступ к `gtk-3.0`/`gtk-4.0`/`qt5ct`/`qt6ct` и `QT_QPA_PLATFORMTHEME=qt5ct`.
- GIMP и CopyQ: в git только темы (`config/GIMP/3.0/themes/TokyoNight/`, `config/copyq/themes/tokyo-night.ini`), профили и история локальные. `link.sh` линкует темы поштучно, `gimprc` — `(theme "TokyoNight")`.

## Система и приложения

- `system.sh`: тачпад, мышь (`AccelProfile flat`, `AccelSpeed 0` — как в GNOME), drop-in NetworkManager `managed=true`, сон по крышке; `/etc/network/interfaces` не трогает.
- Аудио — PipeWire + WirePlumber, громкость — `wpctl-volume` (OSD Dunst/mako, цвет по уровню, Nerd Font значки).
- CopyQ — локальный профиль, в git только тема; `cava`, `btop`, `easyeffects` — конфиги в репозитории.
- Отдельные установщики, не часть `install.sh`: `scripts/additional/install-*` (lamp, laravel, node, npm, wine, yazi, zram, cockpit, printer).
- `a2host` заменяет старые `vhost-add`/`vhost-remove`; `bspwm-session`/`sway-session` ставятся `additional/install-session.sh`.
- DPI-bypass — `local/bin/zapret`: обёртка над Sergeydigl3/zapret-discord-youtube-linux (install/update/start/stop/restart/status/tune/logs), каталог `~/.local/share/zapret-linux`, документация `docs/zapret.md`.

## Проверка

| Что | Как |
|---|---|
| Синтаксис | `bash -n <файл>` |
| Sway | `sway -C -c config/sway/config` |
| Mako / Foot | `timeout 3 dbus-run-session -- mako --config config/mako/config`; `foot -C -c config/foot/foot.ini` |
| Линковка | `tmp=$(mktemp -d); HOME=$tmp ./scripts/link.sh; HOME=$tmp ./scripts/unlink.sh` |
| Git | `git status` чистый, без бэкапов и мусора |

## Устройства и персонализация

- `lamer-deb` — ПК: `DP-2` справа, повёрнутый `HDMI-A-4` слева; `lx15pro-deb` — ноутбук; TravelMate — hostname снять на месте. X11: `DisplayPort-1` / `HDMI-A-3`.
- Hostname-ветки только в `config/bspwm/bspwmrc`, `local/bin/sway-session`, `local/bin/sway-display`; в конфигах Sway условий нет.
- Обои — `~/.local/share/dotfiles/wallpapers/`; выборщика нет и не будет.
