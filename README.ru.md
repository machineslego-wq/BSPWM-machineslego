# BSPWM-machineslego

[English](./README.md) | **Русский**

![Debian](https://img.shields.io/badge/Debian-13%20Trixie-A81D33?logo=debian&logoColor=white)
![Wayland](https://img.shields.io/badge/Wayland-Sway-blue)
![PipeWire](https://img.shields.io/badge/PipeWire-Audio-blue?logo=pipewire&logoColor=white)
![BSPWM](https://img.shields.io/badge/fallback-BSPWM-black)
![Fish](https://img.shields.io/badge/Shell-Fish-green)
![Neovim](https://img.shields.io/badge/Editor-Neovim-57A143?logo=neovim&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)
![Status](https://img.shields.io/badge/status-maintained-brightgreen)

Строгое, плоское рабочее окружение для Debian 13 Trixie в палитре Tokyo Night. Идёт постепенный переезд на Sway/Wayland; BSPWM/X11 остаётся запасной сессией.

> **Статус:** окружение потихоньку переезжает на Sway; BSPWM/X11 остаётся настроенным и запускается, когда Wayland ломается. Ближайшие задачи и отвергнутые идеи — в [TODO.md](./TODO.md).

---

## 🧭 Правило репозитория

> **Если задача решается стоковым модулем — не пиши скрипт.**
> **Если скрипт нужен — запускай его по требованию и сразу завершай.**
> **Без фоновых циклов. Без мёртвого кода.**

Каждая строка кода и каждый запущенный процесс должны оправдывать своё существование. Именно из-за этого правила некоторые фичи **намеренно не реализованы** — а некоторые были удалены после того, как их попробовали (список отвергнутых идей — в [TODO.md](./TODO.md)).

---

![Desktop](screenshots/desktop.webp)

<details>
<summary><b>Показать больше скриншотов</b></summary>
<br>

![fastfetch](screenshots/fastfetch.webp)
![Strwaberry + Cava + Easyeffects](screenshots/theme-demonstration-strawberry-cava-easyeffects.webp)
![VSCode + Obsidian](screenshots/theme-demonstration-vscode-obsidian.webp)
![VSCode + Nautilus](screenshots/theme-demonstration-vscode-nautilus.webp)

</details>

## ✨ Особенности

- **Native Modules First:** Polybar использует стоковые `internal/bspwm`, `internal/xwindow`, `internal/battery`, `internal/backlight`, `internal/network`, `internal/pulseaudio`, `internal/xkeyboard` и `internal/date`. Ноль фоновых bash-циклов; исключение — скрипт статуса Bluetooth: в Polybar 3.7 нет `internal/bluetooth`.
- **Команды по требованию:** `wifi`, `powermenu`, `battery`, `bluetooth`, `unblock-bt`, `power-profile`, `screenshot`, `wpctl-volume`, `dunst-history`, `session-restart`, `cheatsheet-bspwm`, `rice-check`, `theme` и `rice-help` лежат в `~/.local/bin` (PATH), там же набор Sway (обвязка `sway-cheatsheet {rofi|wofi}`, `sway-display`, `sway-record`, `sway-screenshot`, `sway-session`, меню на wofi — `wofi-clipboard`); `wifi`, `battery` и `powermenu` принимают бэкенд меню аргументом (`wifi wofi`/`battery wofi`/`powermenu wofi` в Sway, `rofi` — в BSPWM); флаги окон — в `config/sxhkd/scripts`. Запускаются по хоткею и сразу завершаются.
- **Машинные утилиты:** `start-llm` (llama.cpp), `start-comfy` (ComfyUI), `mount-nas` (NFS), `openrgb-i2c-fix`, `sddm-avatar`, `check-hardware`, `check-strawberry`. Docker-команды машинно-специфичны: проверяют демон и печатают справку, если не хватает аргумента. Хелперы Apache — `vhost-add` / `vhost-remove`: создают и удаляют виртуальный хост (интерактивно, через `sudo`, правят `/etc/apache2` и `/etc/hosts`; `apache2` в `requirements/` не входит).
- **Автоопределение железа:** `polybar/launch.sh` сам находит батарею (`POLYBAR_BAT`), адаптер питания (`POLYBAR_AC`) и карту подсветки (`POLYBAR_BACKLIGHT`) в `/sys/class/…` — имена не захардкожены.
- **Обои — только `feh`:** никакого скрипта-выборщика, state-файла и превью. Два статичных вызова `feh` в `bspwmrc`: landscape на основной монитор, portrait на повёрнутый. Сменить обои = поправить одну строку.
- **Блокировка экрана:** `xss-lock` + `i3lock-fancy` — через 10 минут бездействия, с гашением монитора по DPMS и корректной блокировкой перед сном (`--transfer-sleep-lock`).
- **Современная оболочка:** Fish + промпт Tide (Fisher). Автодополнения, подсветка синтаксиса, git-статус без фоновых демонов. `eza` для списков файлов, `fastfetch` с отдельными конфигами для X11 и TTY.
- **Плавность и плоский дизайн:** Picom с анимациями окон, скруглениями и тенями, без blur и без затемнения неактивных окон. Строгие цвета Tokyo Night.
- **Скругления:** в BSPWM их делает Picom (`corner-radius 15`, тени, анимации); в Sway композитор этого не умеет, поэтому окна тайлятся на всю площадь, а UI (waybar, mako, wofi) скруглён минимально — 5 px. Подробнее — `rice-doc themes`.
- **Профили питания:** Performance / Balanced / Power Saver через PPD. В `power-saver` Picom автоматически переключается на `picom-eco.conf` — без анимаций и теней.
- **Единый стиль:** Polybar, Rofi, Dunst, Picom, Alacritty/Foot, Fish, Cava, Btop, GTK3/GTK4, Qt5/Qt6, GIMP 3, CopyQ, Midnight Commander и Telegram оформлены в Tokyo Night.
- **Workflow:** история буфера (CopyQ в BSPWM, cliphist + wofi в Sway), история уведомлений (Rofi), скриншоты сразу в буфер, мгновенные пометки на скриншоте (swappy) и запись экрана по хоткею (wf-recorder), шпаргалки по хоткеям (Rofi в BSPWM, wofi в Sway), Neovim в стиле базового VS Code со своей шпаргалкой.
- **Запасной Vim:** обычный `vim` из `apt.txt` без плагинов — подсветка синтаксиса почти для всего, гибридная нумерация (абсолютный номер на строке курсора, относительные вокруг) и постоянная история изменений. Конфиг — `~/.vimrc` (`home/vimrc`).
- **Стабильность:** автозапуск в `bspwmrc` защищён от дублей через `pgrep`/`pkill`, поэтому `Super + Alt + R` и полный рестарт сессии не плодят процессы.
- **Несколько машин:** hostname-ветвления в `bspwmrc` (десктоп с двумя мониторами и ноутбуки), но при желании конфиг сводится к одной машине.
- **Запись экрана и OBS (Sway):** скриншоты по хоткеям снимаются напрямую через `grim`/`slurp`; быстрая запись — `wf-recorder` (`Super + Shift + R` — экран, `Super + Shift + Alt + R` — область, повторное нажатие останавливает), клипы без звука (для записи со звуком — OBS), кодек — `libx264` (VAAPI убран: на Intel не использовался, на AMD был непроверенной веткой). Каждое состояние — уведомление, включая код возврата. Тяжёлая запись и демонстрация экрана — через `xdg-desktop-portal-wlr` + PipeWire; Sway сам экспортирует окружение в systemd/dbus, а `portals.conf` направляет `ScreenCast`/`Screenshot` на `wlr`. OBS должен быть запущен как нативный Wayland-клиент. Аннотации к скриншотам — `swappy` (`Super + Shift + A`), история буфера — `cliphist` (`Super + Shift + V`, последние 100 записей).

## 📦 Структура

```text
BSPWM-machineslego/
├── config/                      # симлинки в ~/.config/*
│   ├── alacritty/               # терминал BSPWM/запасной: палитра Tokyo Night, шрифт 10
│   ├── bash/themes/             # пресеты промпта: tokyo-night, tokyo-night-minimal
│   ├── bspwm/bspwmrc            # автозапуск, мониторы, обои, рамки окон
│   ├── btop/                    # системный монитор: конфиг + тема Tokyo Night
│   ├── cava/config              # спектр: 60 fps, градиент Tokyo Night
│   ├── copyq/                   # тема Tokyo Night + меню команд
│   ├── dunst/dunstrc            # уведомления: стек 7, история 20
│   ├── easyeffects/output/      # пресеты эквалайзера/эффектов
│   ├── environment.d/90-qt.conf # QT_QPA_PLATFORMTHEME=qt6ct для GNOME
│   ├── fastfetch/               # graphical.jsonc и tty.jsonc
│   ├── fish/                    # config.fish, fish_plugins, rustup
│   ├── foot/foot.ini            # терминал Sway (по умолчанию)
│   ├── GIMP/3.0/themes/         # тема TokyoNight для GIMP 3
│   ├── gtk-3.0/ gtk-4.0/        # gtk.css: Tokyo Night поверх Adwaita-dark
│   ├── mako/config              # уведомления Sway: стиль dunst
│   ├── nvim/                    # Lua-конфиг, vim.pack
│   ├── picom/                   # picom.conf + picom-eco.conf
│   ├── polybar/                 # config.ini, launch.sh
│   ├── qt5ct/ qt6ct/            # палитры Qt: tokyo-night.conf
│   ├── quickshell/shell/        # исходники QML (не подключены)
│   ├── rofi/config.rasi         # лаунчер/окна/команды
│   ├── swappy/config            # редактор скриншотов: сохранение в «Изображения»
│   ├── sway/config              # сессия Sway: рамки, хоткеи, автозапуск
│   ├── swaylock/config          # экран блокировки: Tokyo Night, обои стола
│   ├── xdg-desktop-portal/      # portals.conf: ScreenCast/Screenshot → wlr
│   ├── sxhkd/                   # sxhkdrc + хелперы хоткеев (scripts/)
│   ├── waybar/                  # config.jsonc + style.css: панель Sway
│   └── wofi/                    # лаунчер Sway; rofi — в BSPWM
├── home/                        # симлинки в ~/*: .bashrc, .vimrc, .xinitrc, .xprofile, .Xresources
├── local/bin/                   # команды в ~/.local/bin: wifi, screenshot, wpctl-volume, ...
├── local/share/mc/skins/        # скин Midnight Commander
├── system/etc/                  # копируется в /etc: touchpad, NetworkManager, interfaces
├── scripts/                     # install.sh, link.sh, unlink.sh, software.sh, install-node.sh, install-laravel.sh, install-lamp.sh, install-sway.sh
├── requirements/                # списки пакетов: apt.txt, apt-system.txt, software.txt, sway.txt
├── docs/                        # инструкции команд и шпаргалки (просмотр: rice-doc <имя>)
├── screenshots/                 # превью для README
├── themes/telegram/             # темы Telegram: .tdesktop-palette + .attheme (тёмная + светлая)
├── wallpapers/                  # обои 1080p/4K и портретные
├── RELEASE.md                   # заметки к текущему релизу (EN + RU)
├── TODO.md                      # планы, отвергнутые идеи, ограничения
└── LICENSE                      # MIT
```

## 🧩 Ядро проекта

Минимальный набор дотфайлов, без которого сессия не поднимется или райс
развалится: запуск, хоткеи, панель, лаунчер, уведомления, терминал и стили.
Всё остальное — обвязка вокруг этого ядра: команды по требованию, установщик,
темы приложений и системные правки.

```text
BSPWM-machineslego/
├── config/
│   ├── bspwm/bspwmrc               # X11: старт сессии, автозапуск, мониторы, обои, рамки
│   ├── sxhkd/sxhkdrc               # X11: все горячие клавиши
│   ├── polybar/
│   │   ├── config.ini              # X11: панель — модули, цвета, шрифты
│   │   └── launch.sh               # X11: запуск панели по мониторам
│   ├── picom/picom.conf            # X11: тени, скругления, размытие
│   ├── rofi/config.rasi            # X11: лаунчер, меню окон и команд
│   ├── dunst/dunstrc               # X11: уведомления
│   ├── alacritty/alacritty.toml    # X11: терминал
│   ├── sway/config                 # Wayland: старт сессии, рамки, хоткеи, автозапуск
│   ├── waybar/
│   │   ├── config.jsonc            # Wayland: панель — модули
│   │   └── style.css               # Wayland: панель — цвета и островки
│   ├── wofi/
│   │   ├── config                  # Wayland: лаунчер и меню
│   │   └── style.css               # Wayland: лаунчер — цвета и размеры
│   ├── mako/config                 # Wayland: уведомления
│   ├── foot/foot.ini               # Wayland: терминал по умолчанию
│   ├── swaylock/config             # Wayland: экран блокировки
│   ├── gtk-3.0/                    # общие стили GTK3: settings.ini + gtk.css
│   ├── gtk-4.0/                    # общие стили GTK4/libadwaita: settings.ini + gtk.css
├── home/
│   ├── xinitrc                     # X11: startx → BSPWM, PATH с ~/.local/bin
│   └── xprofile                    # X11: то же окружение при входе через DM
├── local/bin/
│   ├── sway-session                # Wayland: обёртка запуска — PATH, окружение, карта столов
│   └── sway-display                # Wayland: мониторы, геометрия, обои
└── wallpapers/                     # обои, на которые ссылаются bspwmrc и sway-display
```

Что сюда не входит и почему:

- `local/bin/*` кроме `sway-session` и `sway-display` — команды по требованию
  (`wifi`, `screenshot`, `powermenu`): без них сессия и панель работают, просто
  часть хоткеев ничего не делает.
- `config/nvim`, `btop`, `cava`, `copyq`, `GIMP`, `themes/` — приложения, а не
  рабочий стол.
- `scripts/`, `requirements/`, `system/` — установка и системные правки, не рантайм.
- Шрифты (JetBrainsMono Nerd Font), иконки (Papirus-Dark) и курсор (Bibata) —
  пакеты, а не дотфайлы; без них райс выглядит сломанно, но сессия стартует.

## 📋 Требования

- **ОС:** Debian 13 Trixie, **Wayland** (целевая сессия — Sway, BSPWM/X11 остаётся запасной).
- **Утилиты:** `git`, `sudo`, интернет для первой установки.
- **Аудио:** PipeWire (`pipewire`, `pipewire-audio`, `pipewire-pulse`, `wireplumber`). Модуль Polybar `internal/pulseaudio` работает через `pipewire-pulse`; скрипт громкости использует `wpctl`.
- **Шрифты:** JetBrainsMono Nerd Font (ставит `install.sh`), Papirus-Dark и Bibata (ставятся из `apt.txt`).
- **Flatpak:** опционально. Ставится `install.sh` вместе с Flathub; `link.sh` выдаёт Flatpak-приложениям доступ к темам.
- **Neovim:** `ripgrep` для Telescope (`find_files`, `live_grep`) — есть в `requirements/software.txt`.
- **Vim:** обычный `vim` из `apt.txt` — запасной редактор для правки конфигов (без плагинов); конфиг — `home/vimrc` → `~/.vimrc`.

## 🛠 Установка

```bash
git clone https://github.com/machineslego-wq/BSPWM-machineslego ~/BSPWM-machineslego
cd ~/BSPWM-machineslego
chmod +x scripts/*.sh
./scripts/install.sh
```

- **Только конфиги (без изменений в `/etc`):** `./scripts/link.sh`
- **Дополнительный софт:** `./scripts/software.sh`
- **Node.js / npm:** `./scripts/install-node.sh` (отдельно, см. ниже)
- **PHP / Composer / Laravel:** `./scripts/install-laravel.sh` (отдельно, см. ниже)
- **Локальный веб-стек:** `./scripts/install-lamp.sh` (Apache + PHP + MariaDB + phpMyAdmin, см. ниже)
- **Sway (основная сессия):** `./scripts/install-sway.sh` — ставит пакеты из `requirements/sway.txt` поверх базовой установки: шрифты, иконки, Qt-темы, сеть (`nmcli`/`nmtui` из `network-manager`) и звук (`wpctl` из `wireplumber`) приходят из `apt.txt`. Добавляет пользователя в группу `input` (индикаторы Caps/Num Lock в waybar), конфиги не трогает; `--session` дополнительно добавляет сессию в GDM, которая запускает `sway-session` (обёртка с окружением: под Wayland `xinitrc`/`xprofile` не работают). BSPWM при этом не удаляется: он остаётся запасной X11-сессией. Сам Sway настраивается в `config/sway`: только рамки (pixel 2), без отступов, цвета рамок Tokyo Night, терминал `foot` (`config/foot`; `alacritty` — для BSPWM), waybar вместо Polybar, wofi, мониторы и обои — через `sway-display`, а карту столов генерирует `sway-session` по hostname (на ПК 1–7 привязаны к `DP-2`, 8–10 — к `HDMI-A-4`; ноутбукам и нетбукам достаётся пустая карта, и столы создаются на текущем выходе); конфиг Sway подключает её через include, потому что условий по hostname у Sway нет, а карта должна быть известна до создания первых столов, блокировка — `swaylock` (`config/swaylock`: синее кольцо при вводе, оранжевые символы пароля, те же обои, что на рабочем столе), скриншоты — через `sway-screenshot`, меню Wi-Fi, батареи и питания — через `wifi wofi`, `battery wofi`, `powermenu wofi`, уведомления — `mako` (`config/mako`) в стиле `dunst`
- **Откат:** `./scripts/unlink.sh`
- **Запуск:** `sway-session` из TTY или сессия в GDM, добавленная `install-sway.sh --session`; `startx` по-прежнему поднимает запасной BSPWM.

`install.sh` идемпотентен: повторный запуск не ломает уже установленное. `link.sh` можно запускать в любое время — он делает бэкап старых файлов в `~/.dotfiles-backup-YYYYMMDD-HHMMSS` и переставляет симлинки.

### Что делает `install.sh`

1. **Пользовательский уровень (без sudo):** Neovim AppImage в `~/.local/bin/nvim`, `tree-sitter` CLI ≥ 0.26.1 в `~/.local/bin`, JetBrainsMono Nerd Font в `~/.local/share/fonts`, линковка конфигов через `link.sh`, Fisher + Tide.
2. **Пакеты (sudo):** всё из `requirements/apt.txt`; при наличии **TLP** он удаляется, чтобы не конфликтовать с `power-profiles-daemon`. Ставятся PPD и Flatpak, подключается Flathub.
3. **Системные конфиги:** `system/**` копируется в `/etc/**` с бэкапом в `/etc/dotfiles-backup-YYYYMMDD-HHMMSS`.
4. **Крышка ноутбука:** если есть батарея, пишется `/etc/systemd/logind.conf.d/10-lid-suspend.conf` (`HandleLidSwitch=suspend`); на десктопе шаг пропускается.

### Что делает `link.sh`

- `config/<pkg>` → `~/.config/<pkg>`
- `home/<file>` → `~/.<file>`
- `local/bin/<команда>` → `~/.local/bin/<команда>` — поштучно, чужие файлы в `~/.local/bin` (nvim, tree-sitter) не трогает
- `local/share/mc/skins/*.ini` → `~/.local/share/mc/skins/`
- выставляет `+x` командам из `local/bin`, скриптам SXHKD и `bspwmrc`
- выставляет тему курсора GTK в gsettings (`Bibata-Modern-Ice`, 24) — без этого GTK-приложения рисуют стоковый Adwaita, пока Sway и XWayland показывают Bibata
- при наличии Flatpak выдаёт override'ы: read-only доступ к `xdg-config/gtk-3.0`, `gtk-4.0`, `qt5ct`, `qt6ct`, `xdg-data/themes` и `QT_QPA_PLATFORMTHEME=qt5ct`

## ⚙️ После установки

**Fish и Tide.**
Промпт Tide ставится автоматически. После установки открой терминал и выполни:

```bash
tide configure
```

Мастер настроит стиль, цвета и иконки. `config.fish` уже задаёт цвета Fish в Tokyo Night и алиасы `eza`; для `fastfetch` есть отдельный конфиг для TTY.

**Промпт Bash.**
`~/.bashrc` подключает пресет из `~/.config/bash/themes/<имя>.bash`; имя задаёт `BASH_PROMPT`, по умолчанию `tokyo-night` (Debian → папка → git → стрелка). Ещё два пресета: `tokyo-night-minimal` (одна строка без вызовов `git`) и `empty` — пустой шаблон с закомментированными примерами для своей темы.

Сменить насовсем — поправить строку `BASH_PROMPT=` в `~/.bashrc`; примерить на один запуск — `BASH_PROMPT=tokyo-night-minimal bash`. Если файла нет, остаётся стоковый `\u@\h:\w\$`.

**GNOME Terminal.**
Цвета хранятся не в файле, а в профиле dconf, поэтому в репозитории лежит команда: `gnome-terminal-palette` (`~/.local/bin`) применяет палитру Tokyo Night к профилю по умолчанию — фон, текст, 16 цветов ANSI, курсор и выделение, как в Alacritty/Foot. `gnome-terminal-palette --reset` возвращает цвета темы GNOME. Новые окна подхватывают сразу, открытые — после перезапуска.

**Ptyxis (терминал GNOME).**
Палитра лежит файлом: `local/share/org.gnome.Ptyxis/palettes/tokyo-night.palette`, `link.sh` линкует её в `~/.local/share/org.gnome.Ptyxis/palettes/`. В Ptyxis выбери Preferences → Palette → Tokyo Night.

**Wi-Fi.**
Команда `wifi` (`~/.local/bin`) принимает бэкенд меню первым аргументом: `wifi rofi` в BSPWM, `wifi wofi` в Sway; терминал для пароля — `foot` в Wayland, `alacritty` в X11. Адаптер выбирает `nmcli`, таблицы интерфейсов нет; `HOTSPOT_SSID` / `HOTSPOT_PASSWORD` задаются в начале файла.

**Сеть, Bluetooth и питание без лаунчера.**
Если rofi/wofi недоступны, те же действия есть в терминале — через алиасы из `~/.bashrc` / `config.fish`:

| Действие | Команда |
|---|---|
| Меню Wi-Fi (TUI) | `net` (nmtui) |
| Список сетей | `wifi-list` |
| Подключиться (сохранённый пароль) | `wifi-connect "SSID"` |
| Подключиться (спросить пароль) | `wifi-connect-ask "SSID"` |
| Wi-Fi вкл/выкл | `wifi-on` / `wifi-off` |
| Bluetooth (оболочка) | `bt` (bluetoothctl) |
| Bluetooth вкл/выкл | `bt-on` / `bt-off` |
| Bluetooth: снять rfkill-блок | `unblock-bt` |
| Профиль питания | `pp` / `pp-set bal` (или `eco`, `perf`) |
| Выключить / перезагрузить | `systemctl poweroff` / `reboot` |

Под капотом — `nmtui`, `nmcli`, `bluetoothctl` и `powerprofilesctl`. Полный список команд и алиасов — `rice-help` (или `rh`), поиск по нему — `rice-help wifi`.

Если адаптер залочен (`bluetoothctl show` → `PowerState: off-blocked`), `bluetoothctl power on` возвращает ошибку — `unblock-bt` снимает rfkill-блок (sudo в терминале, pkexec из хоткея) и включает адаптер.

`nmtui` перекрашен в палитру Tokyo Night: `config/newt/colors` (симлинк `~/.config/newt`) подключается из `~/.bashrc` / `config.fish` двумя переменными. `NEWT_COLORS_FILE` — палитра libnewt (`nmtui`, `whiptail`); `NMT_NEWT_COLORS_FILE` — дополнительные наборы самого nmtui (`badLabel`, `plainLabel`, `disabledButton`, `textboxWithBackground`), которые без этого рисуются светлыми плашками. Цвета заданы именами ANSI, поэтому оттенки берутся из палитры терминала, а фон — штатный, без подложки.

У компактных кнопок nmtui (`<OK>`, `<Назад>`, `<Изменить>`) libnewt красит кнопку в фокусе цветом `button`, а без фокуса — `compactbutton`: `actbutton` для них не используется. Поэтому акцентная заливка задана у `button`, приглушённая плашка — у `compactbutton`.

**Обои.**
Выборщика нет. Правь вызовы `feh` в `~/.config/bspwm/bspwmrc`:

- `lamer-deb` (десктоп): `xrandr` выставляет `DisplayPort-1` (основной, 144 Гц) и `HDMI-A-3` (слева, повёрнут), `bspc` раскладывает столы I–IX и X, `feh` ставит landscape и portrait обои.
- любой другой хост: все 10 столов на одном экране и одни landscape-обои.

Пути захардкожены как `$HOME/BSPWM-machineslego/wallpapers/` — если клонируешь репозиторий в другое место, поправь их. Рамки окон: `#24283b` (обычная), `#6b8dd6` (в фокусе), `#bb9af7` (preselect).

**Скин Midnight Commander.**
Установлен в `~/.local/share/mc/skins/tokyo-night.ini`. Переключение: `mc` → `F9` → `Setup` → `Colors` → `tokyo-night`.

**Крышка ноутбука.**
По умолчанию закрытие крышки уходит в сон (экран при этом блокируется через `xss-lock`). Чтобы **блокировать без сна**:

```bash
sudo rm /etc/systemd/logind.conf.d/10-lid-suspend.conf
sudo tee /etc/systemd/logind.conf.d/10-lid-lock.conf > /dev/null <<'EOF'
[Login]
HandleLidSwitch=lock
HandleLidSwitchExternalPower=lock
EOF
sudo systemctl kill -s HUP systemd-logind
```

**Профили питания.**
`Super + Alt + P` или клик по модулю в Polybar. Меню показывает Performance / Balanced / Power Saver, переключение идёт через `powerprofilesctl` и сразу перезапускает Picom с нужным профилем. Ограничение: на Celeron N4120 профиль `performance` недоступен — только `balanced` и `power-saver`.

**Neovim.**
Конфиг на Lua, плагины ставит встроенный `vim.pack` (Neovim 0.12), список — в `lua/plugins.lua`, версии фиксирует `nvim-pack-lock.json`. Первый запуск требует сети: `vim.pack` качает плагины, Mason — LSP-серверы в `~/.local/share/nvim/mason/bin`. Обновление плагинов: `:lua vim.pack.update()` и `:restart`; парсеры Treesitter — `:TSUpdate`. Полная шпаргалка — `rice-doc nvim` (файл `docs/nvim.md`).

**Vim.**
Запасной редактор без плагинов: `home/vimrc` → `~/.vimrc`. Включены подсветка синтаксиса и `filetype plugin indent on`, гибридная нумерация (на строке курсора — абсолютный номер, вокруг — относительные), постоянная история изменений в `~/.vim/undo`, 4 пробела по умолчанию (2 для json/yaml/html/css/scss/js/ts/vue) и типы файлов для конфигов без расширения (`sxhkdrc`, `bspwmrc`, `xinitrc`, `dunstrc`, `picom*.conf`, `qt5ct.conf`, `qt6ct.conf`, `NetworkManager.conf`, `copyq*.conf`, `*.tdesktop-palette`). Цвета берутся из палитры терминала (Tokyo Night в Alacritty), тема не переопределяется. Изменения применяются через `:source ~/.vimrc`.

**Node.js и npm.**
`./scripts/install-node.sh` подключает NodeSource и ставит LTS. Переменные: `NODE_CHANNEL=lts|current|<major>` (по умолчанию `lts`), `UPDATE_NPM=1` — ещё и `npm@latest`. Глобальные пакеты ставятся в `~/.npm-global` (`prefix` в `~/.npmrc`), PATH добавляют и Fish, и bash. Если стоит NVM, он подключается в конце `~/.bashrc` и может переопределить `node`/`npm`.

**PHP, Composer и Laravel.**
`./scripts/install-laravel.sh` ставит `php-cli` и расширения (`mbstring`, `xml`, `curl`, `zip`, `sqlite3`, `intl`, `mysql`), Composer 2 в `~/.local/bin/composer` и глобально `laravel/installer`. Бинарник `laravel` Composer кладёт в `~/.config/composer/vendor/bin` — этого каталога обычно нет в PATH, поэтому скрипт прописывает его в bash и fish (блок `composer-global`). `UPDATE_COMPOSER=1` переустанавливает Composer. Новый проект: `laravel new <name>`; альтернатива — `composer create-project laravel/laravel <name>`.

**Локальный веб-стек.**
`./scripts/install-lamp.sh` ставит Apache, MariaDB, PHP (`mod_php`) и phpMyAdmin по списку `requirements/lamp.txt`: Apache на localhost, MariaDB слушает только `127.0.0.1`, phpMyAdmin — `http://localhost/phpmyadmin`. Создаются две учётки: `devadmin` с полными правами (локальная разработка) и `project` — только на базы с префиксом `project_` (может создавать их по маске). Пароли генерируются случайно и сохраняются в `~/.config/webstack/credentials` (`chmod 600`, в git не попадает), в конце скрипт печатает их. Посмотреть позже: `./scripts/install-lamp.sh --show-passwords`; задать свои: `--password '...'`; перегенерировать: `--reset-passwords`. Скрипт идемпотентен — повторный запуск сохраняет базы и пароли.

**Темы.**
- **GTK3/GTK4:** каталоги переключаются командой `theme on|off` (`off` — стоковая Adwaita для чистого GNOME, `on` — Tokyo Night; та же команда линкует/разлинковывает Qt-конфиги ниже и включает/выключает Flatpak-override'ы — доступ к GTK/Qt-конфигам и `xdg-data/themes`, плюс `QT_QPA_PLATFORMTHEME=qt5ct`; `on` линкует принудительно поверх существующего, реальные каталоги уходят в `~/.dotfiles-backup-*`); `config/gtk-3.0/gtk.css` — полный CSS поверх `Adwaita-dark`: `@define-color` плюс прямые селекторы (Adwaita жёстко прописывает цвета, их приходится переопределять вручную). `config/gtk-4.0/gtk.css` — переменные libadwaita (`:root` с `--*-color`), слой `@define-color` для совместимости и точечные правила там, где libadwaita считает цвет сам (hover в меню). Применение — перезапуск приложения; Flatpak-приложения подхватывают CSS после `theme on` (или повторного `link.sh`).
- **Qt5/Qt6:** палитры `config/qt5ct/colors/tokyo-night.conf` и `config/qt6ct/colors/tokyo-night.conf` (21 роль `QPalette`, формат `#AARRGGBB`), `style=Fusion`, иконки Papirus-Dark. В Sway и BSPWM платформенная тема — `kde`: палитру, стиль и иконки она берёт из `kdeglobals`, потому что KF6-приложения (Dolphin, Okular, Ark) палитру qt6ct игнорируют и оставляют серые виджеты Breeze. qt6ct остаётся фолбэком для систем без Plasma. В GNOME `config/environment.d/90-qt.conf` задаёт `QT_QPA_PLATFORMTHEME=qt6ct` (GDM не читает `~/.xprofile`); плагин Qt5 в Debian регистрирует оба ключа (`qt5ct`, `qt6ct`), поэтому Qt5-приложения вроде VLC тоже получают палитру qt5ct. Цена: Qt перестаёт следовать шрифту и теме GNOME. Применение: `qt5ct`/`qt6ct` или перезапуск приложения; переменной в GNOME нужен повторный вход. `theme off` разлинковывает `qt5ct`, `qt6ct` и `environment.d/90-qt.conf` (Qt возвращается к gtk3/Adwaita); `theme on` линкует обратно. Plasma сбрасывает переменную в `/etc/xdg/plasma-workspace/env/10-plasma-clean-env.sh`, его ставит `kde-migrate`.
- **GNOME Shell:** пользовательской темы нет. Стоковый Shell в GNOME 48 всегда тёмный: Style (`default`/`prefer-dark`) меняет только приложения, а светлый Shell включается лишь `color-scheme=prefer-light` (UI его не выставляет). Полный вариант сохранён в ветке `themes-full`.
- **GIMP 3:** `config/GIMP/3.0/themes/TokyoNight/` подхватывается как пользовательская тема — включи её в GIMP: Preferences → Interface → Theme.
- **CopyQ:** тема `tokyo-night.ini` + меню команд (закрепить, метки). История и геометрия окна в git не попадают.
- **Cava:** `config/cava/config` — спектр в терминале. 60 fps для мгновенной реакции, `noise_reduction = 40`: подъём без задержки, спад резкий, но плавный. Один моно-спектр по всей ширине — низкие частоты слева, высокие справа; градиент по высоте столбика — синий → голубой → фиолетовый → коралловый. Запуск — `cava` (в Alacritty), конфиг читается при старте.
- **Btop:** `config/btop/btop.conf` + `config/btop/themes/tokyo-night.theme`. Тема на той же палитре, что Polybar/Waybar: фон `#1a1b26`, текст `#c0caf5`, акцент `#7aa2f7`, приглушённый `#565f89`. Графики CPU и процессов идут синий → фиолетовый → коралловый, температура и диски — зелёный → жёлтый → красный. `color_theme = "tokyo-night"` ищет тему в пользовательском каталоге, системный путь не захардкожен. Запуск — `btop`; конфиг читается при старте.
- **EasyEffects:** пресеты в `config/easyeffects/output/*.json`. Сервис запускается из `bspwmrc`, если бинарник установлен; для эффектов может понадобиться `calf-plugins` из `requirements/software.txt`.
- **Telegram:** темы лежат в `themes/telegram/` — тёмная `tokyo-night.*` (Tokyo Night с оранжевым акцентом) и светлая `tokyo-night-light.*` (Tokyo Night Day, синий акцент). Каждая в двух форматах: `.tdesktop-palette` (Desktop) и `.attheme` (мобильная/legacy). Автоустановки нет, чтобы не ломать пути Flatpak:
  1. скопируй файл в `~/.var/app/org.telegram.desktop/data/TelegramDesktop/tdata/theme/` (Flatpak) или `~/.local/share/TelegramDesktop/tdata/theme/` (обычная версия);
  2. перезапусти Telegram;
  3. **Чат-фон** → **Изменить тему** → `tokyo-night` (или `tokyo-night-light`).
- **Midnight Commander:** см. скин выше.

**Системные конфиги (`system/etc/`).**
- `X11/xorg.conf.d/30-touchpad.conf` — libinput: tap-to-click, natural scrolling, clickfinger, two-finger scroll, отключение тачпада при наборе.
- `NetworkManager/NetworkManager.conf` — `plugins=ifupdown,keyfile` и `managed=true`, чтобы NM не игнорировал интерфейсы из `/etc/network/interfaces`.
- `network/interfaces` — стандартный `lo` + `source /etc/network/interfaces.d/*`.

**Тонирование обоев под палитру** (по желанию, ImageMagick):

```bash
# тёмная палитра (#1a1b26) — затемнить:
convert /path/to/original.jpg -fill "#1a1b26" -colorize 50% -modulate 80,80,100 /path/to/tokyo-night-wallpaper.jpg

# светлая палитра (#e1e2e7) — высветлить:
convert /path/to/original.jpg -fill "#e1e2e7" -colorize 50% -modulate 120,80,100 /path/to/tokyo-night-light-wallpaper.jpg
```

`-colorize N%` подмешивает цвет палитры (больше — ближе к тону панелей), `-modulate яркость,насыщенность,100` задаёт общий тон. Для светлой темы, если обои вышли слишком близко к панелям, уменьши яркость ниже 120 (например, 110).
**Порталы Sway (OBS, демонстрация экрана, PipeWire).**
Порталы запускаются по D-Bus при первом запросе, поэтому `graphical-session.target` им не нужен. Ломается только окружение: у `xdg-desktop-portal-wlr.service` стоит `ConditionEnvironment=WAYLAND_DISPLAY`, а `systemd --user` не знает переменных Sway, пока их туда не импортируют.

- `config/sway/config` при старте выполняет `dbus-update-activation-environment --systemd --all`: в systemd и dbus попадают `WAYLAND_DISPLAY`, `SWAYSOCK`, `DISPLAY`, `XDG_CURRENT_DESKTOP` и переменные тем/курсора из `sway-session`. Проверка: `systemctl --user show-environment | grep WAYLAND`.
- `config/xdg-desktop-portal/portals.conf` → `~/.config/xdg-desktop-portal/portals.conf`. Направляет `ScreenCast` и `Screenshot` на `wlr`, всё остальное — на `gtk` (это не даёт `xdg-desktop-portal-hyprland` заявить `sway` через `UseIn`).

OBS нужно запускать как Wayland-клиент (`QT_QPA_PLATFORM=wayland obs`), иначе он уйдёт в XWayland. Нужен `slurp`.

## ⌨️ Горячие клавиши

**Полная шпаргалка:** `Super + /` — `cheatsheet-bspwm` (Rofi) в BSPWM, `sway-cheatsheet` (wofi, запасной `rofi`) в Sway; обе с поиском по скрытым тегам, окно BSPWM рассчитано по самой длинной строке, чтобы теги не обрезались. Шпаргалка по Neovim — `rice-doc nvim` (`docs/nvim.md`), по Vim — комментарии в `~/.vimrc`.

### BSPWM: система и запуск

| Комбинация | Действие |
|---|---|
| `Super + Return` | Терминал (Alacritty) |
| `Super + D` | Лаунчер (Rofi drun) |
| `Super + /` | Шпаргалка |
| `Alt + Tab` | Поиск по открытым окнам (Rofi) |
| `Super + E` / `B` / `V` | Thunar / Firefox / VS Code |
| `Super + A` | Микшер звука (pavucontrol-qt) |
| `Super + X` | Датчики (`watch sensors`) |
| `Super + Alt + N` | Wi-Fi менеджер |
| `Super + Alt + T` | Telegram (Flatpak) + WS-прокси |
| `Super + Alt + B` | Детали батареи (Rofi) |
| `Super + Alt + P` | Выбор профиля питания |
| `Super + Alt + H` | История уведомлений |
| `Super + Ctrl + V` | История буфера (CopyQ) |
| `Super + Shift + Q` | Меню питания (Rofi) |
| `Super + Alt + L` | Заблокировать экран |
| `Super + Escape` | Перезагрузить конфиг SXHKD |
| `Super + Alt + Shift + R` | Перезапуск всей сессии (SXHKD, BSPWM, Polybar, Dunst, Picom, аплеты) |

### BSPWM: скриншоты и медиа

| Комбинация | Действие |
|---|---|
| `Super + F1` | Весь экран |
| `Super + F2` | Активное окно |
| `Super + F3` | Задержка 3 секунды |
| `Super + F4` | Активный монитор |
| `Super + Shift + S` | Выделенная область |
| `Fn + яркость` | `brightnessctl` ±5% |
| `Fn + громкость` | OSD громкости ±2% |

Скриншоты сохраняются в подпапку `Screenshots` системного каталога изображений (`~/Изображения/Screenshots` при русской локали — путь берётся у `xdg-user-dir`, а не хардкодится) и кладутся в буфер CopyQ (фолбэк — `xclip`).

### Sway: скриншоты, запись и буфер

| Комбинация | Действие |
|---|---|
| `Super + F1` | Весь экран |
| `Super + F3` | Экран через 3 секунды |
| `Super + F4` | Активный монитор |
| `Super + Shift + S` | Выделенная область |
| `Print` | Весь экран |
| `Super + Shift + A` | Редактор скриншота из буфера (swappy) |
| `Super + Shift + R` | Запись всего экрана вкл/выкл |
| `Super + Shift + Alt + R` | Запись области вкл/выкл |
| `Super + Shift + V` | История буфера (cliphist) |

Скриншоты — подпапка `Screenshots` в системных «Изображениях», записи — `Screencasts` в системных «Видео»: оба пути берутся у `xdg-user-dir`, поэтому при русской локали это `~/Изображения/Screenshots` и `~/Видео/Screencasts`. В swappy `Ctrl+S` сохраняет, `Ctrl+C` копирует в буфер, `Esc` выходит; инструменты — `a` стрелка, `t` текст, `r` прямоугольник, `o` эллипс, `b` кисть, `d` блюр. Быстрая запись идёт без звука — для записи со звуком используется OBS. История буфера хранит последние 100 записей, включая картинки.

### Sway: сессия и окна

Клавиши запуска, медиа и буфера повторяют таблицы BSPWM выше — кроме переключателя окон `Alt + Tab`, которого в Sway нет, и терминала: в Sway это `foot`, в BSPWM — `Alacritty`. Полный список — `sway-cheatsheet` (`Super + /`); ниже то, что отличается в сессии и управлении окнами.

| Комбинация | Действие |
|---|---|
| `Super + Escape` / `Super + Shift + C` | Перечитать конфиг Sway |
| `Super + Shift + E` | Выход из Sway (swaynag) |
| `Super + T` / `Super + Shift + T` | Тайл (гориз./верт.) / вкладки |
| `Super + M` | Стопка (stacking) |
| `Super + S` / `Super + F` | Плавающее окно / на весь экран |
| `Super + C` | Фокус между плавающим и тайлом |
| `Super + W` | Закрыть окно |
| `Super + R` | Режим ресайза (стрелки или HJKL, выход — `Esc`) |
| `Super + Minus` / `Super + Shift + Minus` | Показать скретчпад / спрятать в него |
| `Super + стрелки` или `H/J/K/L` | Смена фокуса |
| `Super + Shift + стрелки` или `Shift + H/J/K/L` | Переместить окно |
| `Super + 1…0` / `Super + Shift + 1…0` | Переключить стол / перенести окно |
| `Super + [` / `]` / `Tab` | Предыдущий / следующий / прошлый стол |

### BSPWM: окна и столы

| Комбинация | Действие |
|---|---|
| `Super + стрелки` | Фокус на окно |
| `Super + Shift + стрелки` | Поменять местами с соседом |
| `Super + H/J/K/L` | Двигать плавающее окно (vim-style) |
| `Super + C` / `Super + Shift + C` | Следующее / предыдущее окно |
| `Super + backtick` / `Super + Tab` | Предыдущее окно / предыдущий стол |
| `Super + O` / `I` | История фокуса назад / вперёд |
| `Super + P/B/,/.` | Родитель / сосед / первое / второе окно |
| `Super + [` / `]` | Предыдущий / следующий стол |
| `Super + 1…0` | Переключение столов |
| `Super + Shift + 1…0` | Перенос окна на стол |
| `Super + W` / `Super + Shift + W` | Закрыть окно / убить процесс |
| `Super + T` / `Super + Shift + T` | Тайл / псевдо-тайл |
| `Super + S` / `Super + F` | Плавающее окно / фулскрин |
| `Super + M` | Monocle |
| `Super + G` | Поменять с самым большим окном |
| `Super + Alt + Q` / `R` | Выйти из BSPWM / перезапустить BSPWM |

### BSPWM: preselect, флаги и размеры

| Комбинация | Действие |
|---|---|
| `Super + Ctrl + стрелки` | Направление preselect |
| `Super + Ctrl + 1…9` | Пропорция preselect |
| `Super + Ctrl + Space` | Отменить preselect для окна |
| `Super + Ctrl + Shift + Space` | Отменить preselect для стола |
| `Super + Y` | Отправить помеченное окно в preselect |
| `Super + Ctrl + M/X/Y/Z` | Флаги: marked / locked / sticky / private |
| `Super + Alt + стрелки` | Растянуть окно |
| `Super + Alt + Shift + стрелки` | Сжать окно |

## 🔄 Обновление и применение изменений

Конфиги живут симлинками: правка файла в репозитории сразу меняет систему. После `git pull` достаточно запустить `./scripts/link.sh` (появятся новые симлинки, старые файлы уйдут в бэкап).

| Что менял | Как применить |
|---|---|
| BSPWM | `bspc wm -r` или `Super + Alt + R` |
| SXHKD | `pkill -USR1 -x sxhkd` или `Super + Escape` |
| Polybar | `~/.config/polybar/launch.sh` |
| Picom | `pkill -x picom`, затем `picom --config <профиль>` |
| Dunst | `pkill -x dunst && dunst &` |
| Vim | `:source ~/.vimrc` |
| Alacritty | автоматически (`live_config_reload = true`) |
| GTK3/GTK4, Qt | перезапуск приложения |
| Всё сразу | `Super + Alt + Shift + R` |

## 🐛 Известные проблемы (Picom и UI)

- **Анимация стека Dunst:** анимируется только первое уведомление. Второе и последующие появляются мгновенно из-за известного конфликта **Picom 12.5** с позиционированием Dunst.
- **Тени контекстных меню:** у контекстных меню Telegram (Flatpak) и Firefox плохо рендерятся тени. Именно поэтому они явно исключены в `picom.conf` (`shadow = false`).
- **Сон на AMD:** на Ryzen 7000-й серии ноутбук может выключаться вместо сна. Добавь `mem_sleep_default=s2idle` в GRUB, если столкнулся с этим.
- **Dunst на нескольких мониторах:** уведомления показываются только на мониторе `0` (`monitor = 0` в `dunstrc`).
- **`window-height` в Picom:** унарный минус не парсится — в правилах пишется `"0 - window-height"` вручную.
- **Порталы Sway на Debian 13:** `xdg-desktop-portal-wlr` пропускается с `unmet condition check ConditionEnvironment=WAYLAND_DISPLAY`, если окружение Sway не попало в `systemd --user`. Работоспособность держит строка `dbus-update-activation-environment` в `config/sway/config`; `graphical-session.target` остаётся inactive намеренно.

## 🗺 Планы

- `1.9.0` выпущен. Заметки к текущему релизу — в [RELEASE.md](./RELEASE.md), история — в [Releases](https://github.com/machineslego-wq/BSPWM-machineslego/releases). Следующая точка — `2.0.0`: уборка и упрощение.
- Окружение постепенно переезжает на Sway/Wayland. BSPWM/X11 никуда не уходит: он остаётся рабочей сессией, на которую можно откатиться, если Wayland сломается, — прежнее решение «не переезжать» отменено (см. [TODO.md](./TODO.md)).
- Текущие задачи, «Сделано», отвергнутые идеи и известные ограничения — в [TODO.md](./TODO.md).

## 📄 Лицензия

MIT
