# TODO

Короткий блокнот: что осталось, что отвергнуто и какие ограничения приняты.

## В плане

- [ ] **Переоценка райса:** вынести не-райс из `local/bin`, заменить кастомные меню (`wifi`, `battery`, `power-profile`) нативными модулями/апплетами, слить дубли — подробный план ниже, в разделе «Разбор райса».
- [ ] Проверить `install.sh --common|--bspwm|--sway` на чистой Debian 13.
- [ ] Проверить `link.sh all` после удаления команд: битые ссылки чистятся, лишние каталоги не линкуются.
- [ ] Тонкий клон только common (`git sparse-checkout`) — если понадобится.
- [ ] Решить судьбу `start-llm` (995 строк + `docs/start-llm.md` 573): если не используется — удалить; если используется — оставить, не обобщать.
- [ ] Держать палитру в 16 компонентах: новые источники цвета не заводить.

## Отвергнуто (не возвращать без просьбы)

- Shell-тема GNOME, темы Firefox, Quickshell.
- Авто-темы, тема из обоев, прозрачность.
- Выборщик обоев и `wallpaper.sh`.
- Генератор палитры/GTK-темы и автогенерация шпаргалок.
- Свои colorscheme и плагины Vim, `sway-maximize`, тень wofi, рамка плавающих окон.
- Обобщение hardware-скриптов (`openrgb-i2c-fix`, `sddm-avatar`).
- Профили-файлы для групп: группы — константы в `link.sh`.

## Ограничения

- Dunst: анимация только у первого уведомления (Picom 12.5).
- `window-height` в Picom: писать `"0 - window-height"`.
- Dunst показывает уведомления только на мониторе `0`.
- Celeron N4120: нет профиля `performance` в PPD.
- Vim без плагинов; LSP и дерево — в Neovim.
- cliphist режет UTF-8; `clipboard` чинит через `iconv`.
- Обои — `~/.local/share/dotfiles/wallpapers/`, выборщика нет.

## Окупаемость (итог разбора)

- Порог: меньше 2 часов и в руки каждый день — писать сразу; больше 5 часов и не экономит клики — не писать.
- Полезное ядро — ≈80 часов, полный райс — ≈200; остальное — украшения и цена поддержки.
- Дорого и не окупается: GTK3 CSS (~25 ч, ломается при мажорном GNOME), пер-апп анимации Picom, лишние пресеты Bash, светлая тема Telegram.
- Правки важнее строк: Polybar (137 правок) не наращивать; `sxhkdrc` (122) — место, где живут баги.
- Палитра живёт в двух полных наборах `themes/desktop/{dark,light}`: смена акцента — правка обоих. Генератор отвергнут, цена принята.
- Два оконника — +20 ч и постоянная синхронизация; оправданы только как путь переезда.
- README на двух языках дороже всего и уже разъезжался с кодом.

## Разбор райса (план для агента)

Снято 14.12.2026. Цель — сократить личный райс без ломки Sway (основная
сессия) и BSPWM (запасная). Это план, а не разрешение удалять всё сразу:
перед удалением проверять ссылки (`grep -R -w <cmd> config scripts docs
*.md`) и, если есть сомнения в использовании, спрашивать владельца.
`install.sh`, `unlink.sh`, `system.sh` без явной просьбы не запускать
(см. `AGENTS.md`).

### Метрики

- `local/bin`: 4102 строки.
- Ядро райса: 1553 строки (38%).
- Не райс: 2549 строк (62%): `start-llm` 995, `start-comfy` 160,
  `zapret` 223, `apt-fix` 241, `sys-check` 228, `a2host` 151,
  `lock-image` 149, `gnome-settings` 138, `mount-nas` 124,
  `openrgb-i2c-fix` 61, `sddm-avatar` 52, `check-hardware` 27.
- Кастомные меню/OSD: `wifi` 157, `power-profile` 100, `battery` 67,
  `wpctl-volume` 57.
- `clipboard` уже один (52 строки); дубль остался только у скриншотов:
  `screenshot` + `sway-screenshot` = 165.
- `scripts/link.sh` линкует **все** `local/bin/*` на всех машинах:
  host-specific команды попадают и на ПК, и на нетбук.
- Ссылки ниже — по `grep` в репозитории, не по истории запусков.

### Этап 1. Вынести не-райс (низкий риск, делать первым)

Цель: в `local/bin` остаётся только то, что относится к райсу/сессии.
Не-райс перенести в `opt/bin/` (или отдельный репозиторий) и линковать
только на нужных хостах; `scripts/link.sh` научить группам. Если
использование не подтверждено — архивировать, а не удалять без следа.

| Файл | Строк | Ссылки в репо | Действие |
|---|---:|---|---|
| `start-llm`, `start-comfy` | 1155 | docs, AGENTS | Не трогать без разрешения владельца (`AGENTS.md`); TODO уже ставит вопрос. Предложить отдельный репо |
| `zapret` | 223 | `docs/zapret.md`, AGENTS | DPI-bypass, не райс; вынести в infra или оставить отдельно |
| `a2host` | 151 | `docs/lamp.md` | В `scripts/` или infra-репо; не держать в общем `local/bin` |
| `apt-fix` | 241 | `docs/apt-fix.md`, `RELEASE.md` | Туда же |
| `sys-check` | 228 | 0 | Архивировать/удалить, если не запускается вручную |
| `gnome-settings` | 138 | 0 | Только для GNOME-машин; вынести из общего `local/bin` |
| `lock-image` | 149 | `docs/lock-image.md`, `RELEASE.md` | SDDM/KDE-темизация, не райс; в `scripts/` |
| `mount-nas` | 124 | 0 | IP захардкожен; заменить systemd automount (`x-systemd.automount`) или удалить |
| `openrgb-i2c-fix` | 61 | TODO | Железо ПК; вынести |
| `sddm-avatar` | 52 | TODO | Вынести |
| `check-hardware` | 27 | 0 | Удалить/архивировать, если не нужен |

Порядок для агента: сначала `git grep -n -w <команда>` по всему репо;
затем перенос/архив; затем обновить `scripts/link.sh`, документацию
(`rice-help`, `rice-doc`, README) и проверить, что `link.sh` не создаёт
битых ссылок.

#### Чистка пакетов (после подтверждения владельцем)

| Пакет | Где | Размер | Почему кандидат |
|---|---|---:|---|
| `kitty` | `scripts/install.sh` COMMON, `config/kitty`, `scripts/link.sh` | ≈22 MiB | **Оставить:** с 14.12.2026 — второй терминал для nvim/yazi с картинками (`Super+Alt+Return`); не удалять |
| `scrot` | `scripts/install.sh` BSPWM | 0 | Не используется; скриншоты на `maim`/`grim`. `slop` не трогать: нужен `maim -s` |
| `lxrandr` | `scripts/software.sh` | — | В системе даже не установлен; для X11 есть xrandr/`lxrandr` не нужен, для Sway — `sway-display` |
| `redshift` | `scripts/software.sh` | ≈1 MiB | Установлен, но нет конфига и автозапуска |
| `udiskie` | `scripts/software.sh` | ≈0 | Установлен, но не автозапускается; либо запустить как апплет, либо убрать |
| `thunar`, `gvfs*` | `scripts/install.sh` COMMON, `$mod+e exec thunar` | ≈3 MiB | Если файловый менеджер — Yazi, Thunar не нужен; см. этап 2 |
| `htop` | `scripts/software.sh` | ≈0 | При наличии настроенного `btop` |
| `micro` | `scripts/software.sh` | ≈14 MiB | При наличии `vim`/`nvim` |
| `xarchiver` | `scripts/software.sh` | ≈2 MiB | При наличии `7zip` и Yazi |
| `gnome-disk-utility` | `scripts/software.sh` | ≈7 MiB | Если хватает `lsblk`/`udisksctl` |
| `mousepad` | `scripts/software.sh`, `mimeapps.list` | ≈2 MiB | Если хватает Neovim/micro; проверить ассоциацию `image/x-xcursor` |
| `copyq` | `scripts/install.sh` COMMON | ≈6 MiB | Локальный, не в репо; нужен X11-буферу — не удалять без замены |

### Этап 2. Заменить кастомные меню апплетами/нативными модулями

Правило: **модуль показывает состояние, апплет даёт меню**. Не держать
два независимых механизма для одного и того же.

| Сейчас | Строк | Замена | Что убрать/поменять |
|---|---:|---|---|
| `wifi` | 157 | `nm-applet` в трее + `nm-connection-editor` / `nmtui` | Скрипт `wifi`; вызовы: `config/waybar/config.jsonc` (`on-click-right`), `config/sway/config` `$mod+Alt+n` (строка ~184), `config/sxhkd/sxhkdrc` (строка ~53) |
| `battery` | 67 | Нативный `battery` Waybar/Polybar + `upower -d` по клику | Скрипт `battery`; вызовы: Waybar `on-click`, Sway `$mod+Alt+b`, sxhkd (~98) |
| `power-profile` | 100 | Waybar: родной `power-profiles-daemon`; Polybar: `exec = powerprofilesctl get` + маленькое меню | Скрипт/picom-переключение; вызовы: Polybar `[module/power-profile]` (~671), Sway `$mod+Alt+p` (~190), sxhkd (~49) |
| `wpctl-volume` | 57 | Нативные `wireplumber`/`pulseaudio` + `wpctl` в хоткеях | Скрипт, если OSD не нужен; вызовы: Sway `XF86Audio*`, sxhkd (~123–131) |
| Bluetooth | — | Waybar `bluetooth` + `blueman-manager` по клику | В Sway не включать `blueman-applet` (нет appindicator, в трей Waybar может не попасть); в BSPWM он уже в `bspwmrc` |
| `thunar` + `gvfs` | — | Yazi + `udiskie` как апплет съёмных дисков | `$mod+e exec thunar` в Sway (~174) / sxhkd (~74) → `yazi-launcher`; пакеты `thunar`/`gvfs*` |
| `powermenu` | 56 | Оставить; `wlogout` — только Wayland-альтернатива | Не обязателен к удалению: работает в обеих сессиях |

Детали и проверки:

- **`nm-applet` уже установлен** (`network-manager-applet`), линкуется с
  `libayatana-appindicator` → StatusNotifierItem; должен появиться в трее
  Waybar (и в `systray` Polybar). Нативный модуль `network` оставить для
  показа; апплет — для подключения/хотспота/VPN. Если в Waybar не
  появится — fallback: `nm-connection-editor` и `nmtui` (alias `net` уже
  есть в shell).
- У `wifi` есть уникальные вещи: скрытая сеть и хотспот с захардкоженным
  SSID/паролем (`BSPWM-Hotspot`). Если они реально используются — не
  удалять целиком, а сократить до 20–30 строк (`nmcli device wifi hotspot`,
  `nmcli device wifi connect ... hidden yes`); пароль из репо лучше убрать.
- **`battery`** — нативный модуль уже показывает заряд/время; скрипт даёт
  здоровье и потребление. Если это меню не нужно — удалить; если нужно —
  заменить на `foot -e sh -c 'upower -d; read'` / `alacritty -e ...`.
- **`power-profile`**: в Waybar уже стоит родной
  `power-profiles-daemon`; скрипт нужен только Polybar и для переключения
  Picom в eco. Если eco-Picom не нужен — убрать эту связку; Polybar
  перевести на `powerprofilesctl get/set`. У родного модуля Waybar нет
  on-click меню — при желании добавить маленький `wofi`-вызов.
- **`bluetooth`**: нативный модуль Waybar уже есть (`ЛКМ` вкл, `ПКМ` выкл);
  для сопряжения добавить `blueman-manager` на клик (или отдельный
  хоткей). В BSPWM `blueman-applet` уже в автозапуске (`bspwmrc:37-38`),
  в Sway он закомментирован (`config/sway/config:139`) — не включать без
  проверки трея.
- **`pavucontrol`** уже есть: Waybar `wireplumber` `on-click-right`,
  Sway `$mod+a`. В Polybar `internal/pulseaudio` — добавить клик, если
  нужно.
- **`udiskie`**: поставить в автозапуск обеих сессий и показывать в трее;
  тогда Yazi как файловый менеджер + udiskie закрывают Thunar/gvfs.
- **`clipboard`**: на X11 — `copyq`, на Wayland — `cliphist` + wofi;
  оставить по одному на сессию, не смешивать.
- **`powermenu`**: кастомный скрипт оправдан (блокировка/выход выбираются
  по сессии). `wlogout` — только если Sway станет единственной сессией.

### Этап 3. Слить дубли

| Пара | Строк | Что сделать |
|---|---:|---|
| `screenshot` + `sway-screenshot` | 165 | Один `screenshot` с определением сессии (`maim`/`grim`, `xclip`/`wl-copy`); обновить Sway/sxhkd/README/docs |
| `wifi`/`battery`/`powermenu`/`power-profile` | 380 | Общий `menu()` helper для rofi/wofi, если меню остаются |
| `cheatsheet-bspwm` + `sway-cheatsheet` | 191 | **Не сливать**: разные хоткеи; автогенератор в TODO уже отвергнут |
| `bspwm-session` + `sway-session` | 200 | **Не сливать**: разное окружение |

### Этап 4. Стратегически

1. **Разделить репо на `rice` и `infra`.** Сейчас `link.sh` линкует все
   `local/bin/*` всегда; host-specific команды (`start-llm`, `a2host`,
   `openrgb`, `sddm-avatar`) попадают на все машины. Сделать группы
   `common`/`pc`/`laptop`/`netbook` (или отдельный репо) и синхронно
   поправить `link.sh`/`unlink.sh`/`install.sh`.
2. **BSPWM как fallback.** TODO уже считает два оконника +20 ч; если
   BSPWM не запускался 1–2 месяца — архивировать X11-стек (bspwm, sxhkd,
   polybar, picom, rofi, dunst, x11-обёртки) в ветку/тег, оставить только
   Sway. Это убирает половину дублей.
3. **`kitty` — второй терминал (решение 14.12.2026):** оставить в
   `scripts/install.sh` COMMON и `scripts/link.sh` COMMON_CONFIG;
   используется по `Super+Alt+Return` для nvim/yazi с картинками.
   Основные терминалы — foot (Sway) и alacritty (X11).
4. **Мониторы:** самописную логику `sway-display` (88 строк + hostname)
   можно заменить `kanshi` (Wayland) и `autorandr` (X11), но это не
   приоритет: сначала этапы 1–3.
5. **README:** два языка дорого и уже разъезжались (см. «Окупаемость»);
   оставить один канонический README + docs.
6. **Новых кастомных скриптов не заводить**, пока есть стоковый
   модуль/апплет (`AGENTS.md`).

### Что не трогать

- `start-llm`, `start-comfy` — AGENTS прямо запрещает без разрешения;
  TODO уже ставит вопрос об их судьбе.
- `sway-session`, `bspwm-session`, `session-cleanup`, `sway-display` —
  plumbing сессий, не «хлам».
- Пары `dunst`/`mako`, `rofi`/`wofi`, `polybar`/`waybar`,
  `alacritty`/`foot`, `i3lock-fancy`/`swaylock`, `xclip`/`wl-clipboard` —
  нужны, пока живы обе сессии.
- `kitty` — второй терминал (с 14.12.2026): `Super+Alt+Return`, для
  nvim/yazi с картинками; не удалять, базовые — foot/alacritty.
- `powermenu` — работает в обеих сессиях; `wlogout` даст только Wayland.
- `wpctl-volume` — если нужен OSD; `sway-record`, `sway-screenshot` — если
  используются их фичи; `dunst-history`, `sway-kill-focused`, `wine-exe`,
  `yazi-launcher` — уникальная функциональность.
- `copyq` — локальный (не в репо), нужен X11-буферу; не удалять без
  замены. `slop` нужен `maim -s`. `mpv` и `vlc` оба нужны для Yazi
  (правило `video/*`, см. `config/yazi/yazi.toml`).

### Приоритет и проверка

Порядок работ:

1. Этап 1 (вынос не-райса + чистка мёртвых ссылок) — максимальный эффект
   без риска для сессии.
2. `wifi` → `nm-applet`/`nmtui` (минус 157 строк).
3. `battery`/`power-profile` → нативные модули/CLI.
4. Слияние clipboard/screenshot.
5. Чистка пакетов.
6. Ревизия BSPWM и разделение репо.

После каждого этапа:

- `git grep -n -w <удалённая_команда>` — не осталось вызовов в `config`,
  `scripts`, `docs`, `README*`, `AGENTS.md`, `RELEASE.md`.
- `bash -n <изменённые_скрипты>`.
- `sway -C -c config/sway/config`.
- Проверка линковки из `AGENTS.md`:
  `tmp=$(mktemp -d); HOME=$tmp ./scripts/link.sh; HOME=$tmp ./scripts/unlink.sh`.
- `git status` чистый, без бэкапов и мусора; коммит/пуш — только по просьбе.
