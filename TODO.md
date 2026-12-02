# TODO

Текущие задачи и планы. Файл на русском: это рабочий блокнот, а не публичная документация.

> **Правило репозитория:** если задача решается стоковым модулем — не пиши скрипт. Если скрипт нужен — запускай по требованию и сразу завершай. Без фоновых циклов. Без мёртвого кода.
> (см. [README.md](./README.md#-rule-of-the-repository) / [README.ru.md](./README.ru.md#-правило-репозитория))

---

## 🚧 Следующий релиз — v2.0.0 (уборка и упрощение)

### ✅ Сделано (ветка 2.0, тега ещё нет)

- **Зачем:** убрать конфликт со стоковой тёмной оболочкой GNOME (приложения красились нашими GTK/Qt-оверлеями поверх Adwaita и ломались на каждом обновлении) и упростить поддержку палитры — 1 426 строк темы против внешнего контракта ушли в ноль, остались статические конфиги.
- **Цвета только у 15 компонентов:** alacritty, bash, fish, bspwm, sway, swaylock, foot, wofi, rofi, waybar, polybar, mako, dunst, nvim, cava. Всё остальное — сток или конфиг без палитры.
- **Удалены из репозитория:** `config/gtk-3.0/gtk.css`, `config/gtk-4.0/gtk.css`, `config/qt5ct`, `config/qt6ct`, `config/environment.d`, `config/quickshell`, `config/GIMP` (тема), `local/bin/theme`, `local/bin/gnome-terminal-palette`, `local/bin/rice-check`, `local/bin/check-strawberry`, `local/share/org.gnome.Ptyxis`.
- **Убраны из git, остались на диске:** `config/cava/shaders/`, `config/copyq/copyq.conf`, `config/copyq/copyq-commands.ini` (в git только тема CopyQ).
- **Тёмная тема без палитр:** `settings.ini` — четыре ключа; `link.sh` выставляет `gtk-theme=Adwaita-dark`, `color-scheme=prefer-dark`, курсор; Qt через `QT_QPA_PLATFORMTHEME=gtk3`; Flatpak — доступ к `gtk-3.0`/`gtk-4.0` и `QT_QPA_PLATFORMTHEME=gtk3`, старые override'ы снимаются.
- **Осталось как было:** picom, EasyEffects, fastfetch, btop (с темой), CopyQ (тема), MC-скин, newt/colors, Telegram-темы, обе сессии и скрипты райса.

### 📝 План: генератор палитры (шаблоны)

Цель — менять тему правкой одного файла, а не 20 конфигов: `palette.toml` + шаблоны → генератор пишет конфиги. Пока не начато, ниже — инвентаризация и оценка.

**Сколько файлов и цветов придётся перевести на шаблоны** (вхождения `#hex`/bare-hex в текущем дереве):

| Файл | Вхождений | Формат |
|---|---:|---|
| `themes/telegram/tokyo-night.tdesktop-palette` | 406 | JSON-подобный |
| `themes/telegram/tokyo-night-light.tdesktop-palette` | 406 | JSON-подобный |
| `local/share/mc/skins/tokyo-night.ini` | 131 | INI (`fg;bg`) |
| `config/btop/themes/tokyo-night.theme` | 47 | INI-тема |
| `config/polybar/config.ini` | 36 | INI |
| `config/alacritty/alacritty.toml` | 30 | TOML |
| `config/foot/foot.ini` | 24 | INI (hex без `#`) |
| `config/sway/config` | 22 | sway-конфиг (`client.*`) |
| `config/mako/config` | 18 | INI |
| `config/swaylock/config` | 18 | INI (hex без `#`) |
| `config/nvim/lua/theme.lua` | 15 | Lua |
| `config/copyq/themes/tokyo-night.ini` | 14 | INI |
| `config/fish/config.fish` | 14 | fish (`fish_color_*`) |
| `config/waybar/style.css` | 11 | GTK CSS |
| `config/dunst/dunstrc` | 10 | INI |
| `config/bash/themes/tokyo-night.bash` | 10 | shell |
| `config/rofi/config.rasi` | 8 | rasi |
| `config/cava/config` | 6 | INI |
| `config/wofi/style.css` | 5 | GTK CSS |
| `local/bin/wpctl-volume` | 5 | shell (цвета OSD) |
| `local/bin/bluetooth` | 3 | shell (маркап Polybar) |
| `config/sxhkd/scripts/{flag,to-preselect}.sh` | 5 | shell (dunst-хинты) |
| `config/bspwm/bspwmrc` | 3 | shell (`feh`/рамка) |
| Telegram `.attheme` (2 файла) | 27 | свой формат |

Итого **≈ 24 файла, ≈ 1 280 вхождений цвета**. Из них Telegram — 839 (65 %), без Telegram — **20 файлов и ≈ 440 вхождений**.

**Этапы**

1. `palette.toml`: база (10–12 hex) + семантические роли + роли на приложение (`mako.border`, `dunst.frame`, `swaylock.ring`, `sway.client.focused`, `btop.*`). ~40–60 ключей.
2. Шаблоны: текущие конфиги с hex, заменёнными на `{{role}}`; генератор только подставляет, комментарии и структура остаются.
3. `scripts/theme-gen`: `--check` (сравнить без записи) и `--write` (обновить `config/`), вариант темы (`--variant default|day`).
4. Миграция группами: терминалы → панели → меню → уведомления → WM → приложения → Telegram последним.
5. Проверка: `theme-gen --check` в ручном чек-листе, `bash -n`/`sway -C`/`foot -C` после генерации.
6. Откат — `git revert`; сами конфиги остаются в git, шаблоны рядом.

**Цена и окупаемость**

| Этап | Часы |
|---|---:|
| Карта ролей | 3–4 |
| Шаблоны (20 файлов) | 6–8 |
| Генератор + `--check` | 2 |
| Миграция и проверка на двух машинах | 3–4 |
| **Итого** | **14–17** |

Ручная смена всей палитры сейчас — ~2,5–3 ч (440 вхождений, 20 файлов) плюс Telegram отдельно (в редакторе темы, ~2–3 ч). Генератор — ~20–30 минут на тему. Окупается при **6–8 сменах темы**; за историю (592 коммита) значений цветов касались 18 коммитов, но полноценных смен палитры было ~4–6 (Day, strict Tokyo Night, ч/б и откат, 2.0). Плюс постоянный налог: правка цвета идёт через шаблон, а не напрямую.

**Решение:** делать, если планируется 6+ тем/экспериментов или вторая полноценная тема (Day/другая палитра). Иначе — отложить. Пилот на 2–3 ч: `palette.toml` + генератор + 3 файла (waybar, wofi, alacritty), чтобы проверить пайплайн, и только потом расширять.

**Следующий шаг (когда будет вопрос «что делаем»):** пилот генератора — `palette.toml`, `scripts/theme-gen` с `--check/--write`, шаблоны только для `waybar/style.css`, `wofi/style.css` и `alacritty.toml`. Ничего не начинать без явной команды.

### ⏳ В плане

- [x] **Разобраться с WM-скриптами.** Цифры, таблица и «что на что» менять — в разборе ниже. Сделано: `wifi`/`battery` сведены, `power-profile` упрощён, `wpctl-volume` переименован, `window` убран из Sway, сверка шпаргалок убрана, VAAPI в `sway-record` убран.
- [x] **Батарея — `battery` на `upower`.** Скрипт переписан: `upower -e` → `/battery_`, `upower -i` + `awk`, `LC_ALL=C`; один `battery {rofi|wofi}` — rofi (6 строк) или wofi (`dynamic_lines`). `upower` добавлен в `requirements/apt.txt`. Вариант с `watch` не понадобился.
- [x] **Проверить обвязку: `wpctl-volume`, скриншоты, шпаргалки, Bluetooth.** Критерий и вердикты — в разборе ниже. Сделано: `window` убран из Sway, `wpctl-volume` переименован; Bluetooth-индикатор добавлен в Polybar (`custom/script`, в 3.7 нет `internal/bluetooth`).
- [x] **Пересмотреть остальные скрипты райса.** `check-strawberry` и `rice-check` удалены в 2.0; остальные проверены и оставлены: `check-hardware`, `mount-nas`, `openrgb-i2c-fix`, `sddm-avatar`, `start-*`, `vhost-*`, `rice-help/doc`.
- [ ] **Переезд на Sway/Wayland — постепенно.** Sway становится повседневной сессией, BSPWM/X11 остаётся рабочей запасной сессией на случай поломок (его не удалять и не ломать). Переносить по одной вещи: хоткеи, панель, меню, OSD, темы. Прежнее решение «на Wayland не переезжаем» отменено.
- [x] **Локальный веб-стек: Apache2 + PHP + MariaDB + phpMyAdmin.** Отдельный `scripts/install-lamp.sh` по образцу `install-laravel.sh` (пока только план, скрипт не писать). Ставит `apache2`, `mariadb-server`, PHP и расширения, `phpmyadmin`; включает `mod_rewrite`/`mod_headers`, включает и запускает сервисы. PHP-интеграцию выбрать: `libapache2-mod-php` (проще для локалки) или `php-fpm` + `proxy_fcgi` (ближе к проду); пакеты PHP не дублировать с `install-laravel.sh`. Две учётки БД: `devadmin` — полные права для локальной разработки; `project` — только на базы проектов (маска `project_%`, без глобальных привилегий; проверить, что может создавать базы по маске). Пароли генерировать (`openssl rand`), писать в `~/.config/webstack/credentials` с `chmod 600`, в git не коммитить. phpMyAdmin — через `dbconfig-common` (preseed) или свой `config.inc.php` с cookie-auth и blowfish; выбрать алиас `/phpmyadmin` или отдельный vhost. MariaDB слушает только `127.0.0.1`, Apache по умолчанию — только localhost; анонимные пользователи и тестовая база удаляются. Скрипт идемпотентен, поддерживает `--reset-passwords`; в конце печатает URL и путь к файлу с паролями. После реализации обновить README (оба), AGENTS и requirements.

### 📝 Разбор: скрипты BSPWM/Sway

Смотрел только то, что завязано на оконный менеджер: вызовы из `sxhkdrc`, `sway/config`, polybar/waybar и меню. Всего ~1380 строк; в таблице они сгруппированы по парам X11/Sway. «Переусложнено» здесь = кода больше, чем функций, и часть кода не выполняется ни на одной из машин.

| Скрипт | Строк | Вердикт | Что делать |
|---|---:|---|---|
| `wifi` | ~100 | упрощён | один скрипт `wifi {rofi\|wofi}` — сделано |
| `battery` | ~55 | упрощён | один скрипт `battery {rofi\|wofi}` — сделано |
| `power-profile` | ~40 | упрощён | один блок `set` → picom → notify → restart panel — сделано |
| `powermenu` | 40 | упрощён | один скрипт `powermenu {rofi\|wofi}` — сделано |
| `dunst-history` | 16 | нормально | не трогать |
| `screenshot` + `sway-screenshot` | 165 | нормально | `window` убран из Sway, в X11 оставлен (одна строка) |
| `sway-record` | 168 | нормально | VAAPI убран, `libx264` + уведомления с кодами — сделано |
| `sway-display` + `sway-session` | 155 | нормально | не трогать |
| `wpctl-volume` | 56 | нормально | общий для двух сессий, оставить |
| `wofi-clipboard` + `session-restart` | 38 | нормально | не трогать |
| `cheatsheet-bspwm` + `sway-cheatsheet` | 169 | данные, не код | оставить; автопроверку не делать |

**`battery` + `wofi-battery` (было 214 строк).** Файлы различаются 12 строками: бинарник меню и `--lines`, остальное — копия. Внутри своё чтение `/sys`: три ветки определения заряда (`capacity`, `energy_*`, `charge_*`) и три ветки здоровья (`health`, `energy_full/…_design`, `charge_full/…_design`). На `lx15pro-deb` есть `capacity`, нет `health` и нет `charge_*` — то есть работает одна ветка, остальные мёртвые. `upower -i /org/freedesktop/UPower/devices/DisplayDevice` отдаёт всё сразу: `percentage`, `state`, `energy-rate`, `capacity` (здоровье), а при разряде ещё `time to empty`/`time to full`. Парсить только с `LC_ALL=C`: в `ru_RU` дробные через запятую (`54,72 Wh`). **Сделано:** один `battery {rofi|wofi}` (~55 строк) читает `upower -i`; `rofi` — 6 строк, `wofi` — `dynamic_lines`. `upower` добавлен в `requirements/apt.txt`. Вариант с `watch` не понадобился.

**`wifi` + `wofi-wifi` (было 301 строка).** Две почти одинаковые копии: различались 73 строки из 150 (фронтенд `rofi`/`alacritty` против `wofi`/`foot` и хелперы). Что раздувало: таблица интерфейсов по hostname ради `ifname`; иконки сигнала и разбор SSID по `:`; перезагрузка адаптера вместо выключения точки; копия меню и терминала.

**Сделано:** один `local/bin/wifi` с аргументом `rofi`/`wofi` — меню и терминал (`alacritty`/`foot`) выбираются в одном `case`. Таблица интерфейсов убрана: `nmcli device wifi hotspot` сам выбирает адаптер. Список сетей — `󰤨 | SSID` (`nmcli -t --escape no -f SIGNAL,SSID` + `read` с `IFS=:`; SSID — весь остаток после первого `:`, поэтому двоеточие в имени не ломает строку; иконку уровня даёт `signal_icon`, при выборе `${SSID#*| }` срезает иконку вместе с разделителем). Хотспот выключается `nmcli connection down Hotspot`. `wofi-wifi` удалён, хоткеи и waybar зовут `wifi rofi` / `wifi wofi`.

**`power-profile` (было 71 строка).** Три копии блока «`powerprofilesctl set` → `restart_picom` → `notify-send`» сведены в один блок: меню задаёт `profile`/`conf`/`label`, дальше `set`, перезапуск Picom, уведомление и `polybar-msg cmd restart`. Панель перезапускается только при смене профиля и сразу показывает новый значок, поэтому `interval` — 60 с, лишь для внешних изменений (battery-aware, ручной `set`). Hook у `custom/script` нет, но он и не нужен. В Sway скрипт не нужен — профиль переключает модуль `power-profiles-daemon` в waybar.

**Что не трогаем.** `dunst-history` — 16 строк `dunstctl history | jq | rofi`. `screenshot`/`sway-screenshot` — разница платформ (`maim`/`grim`, CopyQ/`wl-copy`, `slurp`/jq), пропорциональна. `sway-record` — сложность оправдана мультимонитором, `SIGINT` и чётными сторонами области; VAAPI убран. `sway-display` — ретрай IPC при старте, без него `exec_always` срабатывает раньше готовности Sway. `sway-session` — переменные окружения и карта столов по hostname. `wpctl-volume`, `wofi-clipboard`, `session-restart` — мелкие и по делу. Шпаргалки — данные с иконками, не код; автопроверку сняли (см. «Отвергнуто»).

**Решения после второго прохода (не пересматривать без просьбы):**
- `theme on|off` — не костыль. В GNOME пользовательский GTK-CSS не применяется и приложения красятся Adwaita, поэтому `off` возвращает сток (включая `environment.d/90-qt.conf`: Qt снова gtk3); в Sway/BSPWM тема остаётся включённой.
- `wifi`/`battery`/`powermenu` с `wofi` — ручной запасной бэкенд, хоткеи зовут `rofi`. `wifi wofi` запускает `foot`, которого нет в `requirements/` — известное ограничение.
- `sway-record` (коды завершения и лог), `sway-session` (окружение сессии), скрытые теги шпаргалок — необходимость, не упрощать.
- Шпаргалки — ручные данные с иконками; автопроверка в `rice-check` убрана, дрейф ловится глазами.
- `config/quickshell` — исходники закрытого эксперимента (Quickshell против waybar/wofi на Sway); отдельные утилиты выиграли, исходники оставлены как архив, не подключены и не удаляются.

### 📝 Разбор: что из обвязки окупается

Критерий: скрипт оправдан, если даёт то, чего нет в стоке, — **артефакт** (файл, история), **обратную связь** (OSD, уведомление), **тему** или **одно нажатие вместо TUI**. Не оправдан, если повторяет показания панели или оборачивает стоковый TUI без выигрыша.

| Команда | Где живёт | Сток | Что добавляет скрипт | Вердикт |
|---|---|---|---|---|
| `wpctl-volume` | обе сессии | `wpctl` + модуль панели | OSD у курсора, цвета по уровню, mute | оставить |
| `screenshot`, `sway-screenshot` | X11 / Sway | `maim` / `grim` + `slurp`, буфер | файл в `Pictures/Screenshots`, уведомление, режимы задержка/монитор/область, `annotate` | оставить; `window` убран из Sway |
| `cheatsheet-bspwm`, `sway-cheatsheet` | обе | нет | поиск по хоткеям с русскими тегами | оставить; сверку не делать |
| `power-profile` | только BSPWM | модуль PPD в waybar (Sway) | меню выбора + перезапуск picom | упрощён, оставлен в X11 |
| `wifi {rofi\|wofi}` | обе сессии | `nmcli`, `nmtui`, `nm-connection-editor` | один клик, тема, пароль в терминале | фича — да, ~100 строк — ок |
| Bluetooth | обе | `bluetoothctl` в waybar, `bluetooth` в Polybar | индикатор и вкл/выкл по клику | оставить |

**`wpctl-volume`.** `wpctl set-volume … 2%+` — сток, панель показывает процент, но она не под курсором: когда жмёшь Fn, смотреть надо туда, где сейчас глаза. OSD и есть фича. 56 строк — в основном комментарии и маппинг `category` для mako (dunst-хинты `frcolor`/`hlcolor` mako не понимает), без него OSD потеряет цвета.

**Скриншоты.** Сток (`grim -g "$(slurp)" - | wl-copy`) кладёт только в буфер: файла на диске нет, монитор/задержка — отдельными командами. Ценность скрипта — файлы в `Screenshots` и действия по хоткеям. Из Sway убран режим `window`: геометрия бралась через `jq` по дереву, с активным окном это работало не всегда; в X11 `screenshot window` остался — там `maim -i` в одну строку.

**Шпаргалки.** Данные, а не код: 169 строк статического текста с иконками. Ценность — обнаружимость, цена — дрейф. Автопроверка комбинаций в `rice-check` была добавлена и затем убрана как переусложнение: парсер читал человеческий текст, но не проверял описания (пропустил «Громкость +5%»), а README/AGENTS всё равно не покрывал. Генератор на TSV тоже отклонён — см. «Отвергнуто».

**`power-profile`.** В Sway профиль переключает родной модуль PPD в waybar — скрипт там не нужен. В BSPWM альтернативы нет (в polybar нет модуля PPD), поэтому меню оставлено, но переписано: меню задаёт параметры, дальше один блок `set` → Picom → notify → restart панели; `interval` 60 с — только для внешних смен. На стационаре разница между профилями меньше — модуль можно скрыть, если он не нужен.

**Wi-Fi.** Сток умеет всё (`nmcli`, `nmtui`, `nm-connection-editor`), но `nmtui` — целый TUI ради одного клика. Ценность меню — один клик по панели/хоткею и тема. Две копии по 150 строк сведены в один `wifi {rofi|wofi}`; радикальный вариант с `nmtui` не понадобился.

**Bluetooth.** В waybar — стоковый модуль, в Polybar — `custom/script` (`local/bin/bluetooth`), потому что в 3.7 нет `internal/bluetooth`. `blueman-applet` убран из `bspwmrc` и `session-restart`: его заменяет модуль панели.

**Итог по обвязке:** `wpctl-volume` и скриншоты оставить (`window` только в X11), `power-profile` упрощён и остаётся только в X11, Wi-Fi и батарея сведены к одному скрипту, Bluetooth не трогать.

### 📝 Разбор: окупаемость райса

Смотрел только оформление: панели, меню, уведомления, композитор, темы, терминалы и консольные утилиты. EasyEffects, `start-llm`, `vhost-*`, `mount-nas`, `kde-migrate` и порталы сюда не входят. Два оконника переусложнением не считаются: каждый компонент оценён в своей сессии.

**Критерий.** Цена — рабочие строки (без комментариев), правки за полгода (всего 580 коммитов) и хрупкость внешнего контракта. Отдача — используется каждый день, экономит клики, даёт артефакт. Шкала: **A** — окупается с запасом, **B** — окупается, **C** — окупается только замороженным, **D** — не окупается.

| Компонент | Цена | Отдача | Окупаемость |
|---|---:|---|---|
| **Polybar** (X11) | 786 / 332 стр., 16 модулей, 74 из 580 правок | вся панель X11 | **B** — окупается, но это самый горячий файл; модули не наращивать |
| **Waybar** (Sway) | 505 / 334 стр., 57 правок | панель Sway | **B+** — окупается, направление переезда |
| **Rofi** | 217 / 186 стр., 7 меню, 15 правок | лаунчер и все меню X11 | **A** — дёшево и каждый день |
| **Wofi** | 165 / 106 стр., 15 правок | лаунчер и меню Sway | **A** |
| **Dunst** | 137 / 61 стр., 8 правок | уведомления X11, история | **A** |
| **Mako** | 116 / 56 стр., 9 правок | уведомления Sway, OSD | **A** |
| **Picom** | 442 / 375 стр., 9 блоков правил, 16 правок | скругления, тени, fading | **B−**: база окупается, пер-апп анимации — самая хрупкая часть |
| **GTK3 CSS** | 1210 / 1020 стр., 185 селекторов, +6,3 тыс. строк за полгода | все GTK3-приложения | **C** — окупается только замороженным |
| **GTK4 CSS** | 120 / 112 стр. | libadwaita/GTK4 | **A** — дёшево и обязательно |
| **Qt-палитры** | 96 стр. на qt5ct + qt6ct | Qt-приложения | **A** по цене; в Sway/BSPWM это фолбэк, тема — `kde` |
| **Sway/BSPWM-оформление** | ~10 стр. из 346/182 (рамки, gaps) | вид окон | **A** |
| **Sxhkd** | 241 / 98 стр., 53 правки | хоткеи X11 | **A**, хотя это управление, а не декор |

| Компонент | Цена | Отдача | Окупаемость |
|---|---:|---|---|
| **Alacritty** | 157 / 73 стр., 10 правок | терминал X11 | **A** |
| **Foot** | 92 / 40 стр., 2 правки | терминал Sway | **A** |
| **Cava** | 57 / 26 стр. + 5 шейдеров (8 КБ), 3 правки | визуализатор; используется не на всех машинах | **B** — конфиг держать; шейдеры в конфиге не подключены |
| **Btop** | 248 / 76 стр. + тема, 3 правки | системный монитор | **B** — дёшево, но btop перезаписывает конфиг |
| **Fastfetch** | 115 стр., 2 конфига | приветствие в терминале | **B** — чистая эстетика, но дёшево |
| **Neovim** (тема/UI) | 67 стр. из 638 | вид редактора | **A** внутри nvim; сам nvim — инструмент |
| **GIMP** | 1 файл 2,2 КБ в git (824 КБ на диске — runtime, не трекается) | тема GIMP | **A** — образцовая организация |
| **CopyQ** | тема 3,8 КБ + команды 1,1 КБ | буфер X11 | **B** — дёшево, в Sway дублируется cliphist |
| **MC skin** | 3 КБ | файловый менеджер | **A** |
| **Telegram** | 4 файла, 69 КБ | тема Telegram | **B** — тёмная нужна, светлая «на всякий случай» |
| **Newt** | 60 стр. | nmtui в палитре | **A** |
| **Swaylock** | 84 стр., 6 правок | экран блокировки Sway | **A** |
| **Swappy** | 13 стр. | пометки на скриншоте | **A** |
| **Bash-промпт** | 188 стр., 3 пресета | промпт | **B** — дефолт нужен, 2 пресета не используются |
| **Fish-палитра** | ~20 стр. | цвета fish | **A** |
| **GNOME Terminal / Ptyxis** | 55 стр. + 326 Б | палитра в GNOME | **C** — нужно только в GNOME, но дёшево |
| **Quickshell** | 3166 стр., 7 коммитов | 0 в `main` | эксперимент закрыт: отдельные утилиты выгоднее — архив, не трогать |

**Выводы.**

- **Отдачу дают ~10 дешёвых компонентов:** rofi, wofi, dunst, mako, alacritty, foot, newt, swappy, swaylock, MC-скин. Статические конфиги с устойчивым контрактом — не трогать.
- **Цену дают три вещи:** GTK3 CSS (1020 рабочих строк, 185 селекторов), Polybar (74 правки) и пер-апп анимации Picom. GTK — заморозить, Polybar — не наращивать.
- **Палитра лежит в 25 файлах:** смена одного акцента = 25 правок. Генератор отвергнут, значит цена принимается осознанно — но «просто поменять цвет» здесь дорого.
- **Cava используется не на всех машинах**, поэтому конфиг не мёртвый. Но 5 шейдеров в `config/cava/shaders` не подключены ни одной строкой конфига — это мёртвый груз (8 КБ), а не часть райса.
- **Quickshell — закрытый эксперимент, а не резерв под Hyprland:** на Sway сравнивали, что выгоднее — свой Quickshell или waybar/wofi/скрипты. Выиграли отдельные утилиты: переносимость выше, релиза Quickshell ждать долго. Исходники оставлены как архив; в `main` отдачи 0, но и обслуживания 0 — не удалять.
- **Документация стареет быстрее кода:** в `README.md`, `README.ru.md` и `TODO.md` написано `noise_reduction = 40`, в конфиге — `20`.
- **Два оконника** — не переусложнение: дублирование UI-стека (polybar/waybar, rofi/wofi, dunst/mako, alacritty/foot) — цена переезда, а не района.

**Если руки дойдут (без спешки):** убрать `config/cava/shaders` (если не включать), поправить цифру cava в README/TODO, решить судьбу светлой темы Telegram и двух неиспользуемых промптов, при упрощении Picom резать пер-апп анимации, а не базу. GTK3 не трогать до поломки.

Короткий список «не трогать» — в `AGENTS.md`, раздел «Райс: что заморожено».

### ✅ Сделано

- [x] **Высота меню по числу пунктов.** Wofi без `--lines` висит на `height=400`, потому что `dynamic_lines` не работает при `lines=0`. Теперь `--lines` = пунктов + 1 (место под поле ввода), но не меньше 8 строк; `wifi` — до 16, `clipboard` — до 20. Rofi с `fixed-height` больше не держит пустые строки: `wifi` 5 (сети до 12), `battery` по числу строк upower, `powermenu` 4, `power-profile` 3.
- [x] **`powermenu` — один скрипт на обе сессии.** `local/bin/powermenu {rofi|wofi}`: один список действий, `rofi`/`i3lock-fancy`/`bspc quit` для BSPWM и `wofi`/`swaylock`/`swaymsg exit` для Sway выбираются одним `case`. `wofi-powermenu` удалён; хоткеи, Polybar, waybar и `swaylock` обновлены. 67 → 40 строк, список и логика в одном месте.
- [x] **`sway-record`: libx264 и уведомления с кодами.** VAAPI-детект убран — на Celeron не использовался, на AMD был непроверенной веткой; всегда `libx264`. Каждое состояние теперь видно в уведомлении: старт, отмена `slurp`, ошибка запуска с кодом и хвостом лога, завершение или аварийное прерывание с кодом. Внутренний `--run` пишет код в `$XDG_RUNTIME_DIR/sway-record.rc`, поэтому старт различает «работает» и «упало сразу».
- [x] **Bluetooth-индикатор в Polybar.** В 3.7 нет `internal/bluetooth`, поэтому `[module/bluetooth]` — `custom/script` с командой `bluetooth`: `󰂲 DISABLED` / `󰂲 OFF` / `󰂯 ON` / `󰂱 N`. ЛКМ — `bluetooth on`, ПКМ — `bluetooth off`, опрос раз в 5 с. Иконки и логика — как у стокового модуля waybar. `blueman-applet` убран из автозапуска и `session-restart`, запущенный процесс завершён.
- [x] **Удалены `yacht` и `vllm-setup`.** Следов использования нет: на ноутбуке не установлен Docker, нет `~/vllm-models` и `~/.config/vllm/api-key`; Yacht — веб-UI к Docker, его задачи покрывает `docker` CLI, а vLLM/ROCm для Qwen не запускался. Убраны файлы, симлинки, упоминания в README/requirements; Docker остаётся для `start-llm`.
- [x] **Шпаргалки сверяются с конфигами (позже убрано).** В `rice-check` была добавлена проверка: каждая комбинация из `sxhkdrc` и `sway/config` должна быть в `cheatsheet-bspwm` / `sway-cheatsheet`. Раскладка `super + {a,b}` раскрывалась, группы шпаргалки разворачивались в клавиши. Позже проверка удалена как переусложнение: парсер не проверял описания и не покрывал README/AGENTS.
- [x] **`window` убран из `sway-screenshot`.** Геометрия активного окна собиралась через `jq` по дереву Sway — костыльно и ненадёжно. Режим и хоткей `Super + F2` удалены, в X11 `screenshot window` остался (`maim -i` в одну строку). `sway-cheatsheet`, README и AGENTS обновлены.
- [x] **Батарея — один скрипт на обе сессии.** `local/bin/battery {rofi|wofi}`: в BSPWM — rofi (24em, 6 строк), в Sway — wofi (`dynamic_lines`), без `--lines`. Общий `upower`-блок и заглушка «Нет данных» в одном месте; `wofi-battery` удалён, хоткей Sway зовёт `battery wofi`, ПКМ по модулю батареи в waybar — тоже. ~55 строк вместо 87.
- [x] **`power-profile` — один блок вместо трёх копий.** Меню задаёт `profile`/`conf`/`label`/`note`, дальше `powerprofilesctl set`, перезапуск Picom с нужным конфигом (`picom.conf` / `picom-eco.conf`), уведомление («анимации включены» / «анимации и тени отключены») и `polybar-msg cmd restart` — значок обновляется сразу. `interval` 60 с нужен только для внешних смен профиля. ~40 строк вместо 71.
- [x] **`volume` → `wpctl-volume`.** Имя говорит, чем управляет команда: `wpctl` (PipeWire), а не «громкость вообще». Общий для обеих сессий, поэтому в `sxhkdrc` и `config/sway` вызовы заменены на `wpctl-volume up/down/mute`; старая ссылка `~/.local/bin/volume` удалена. `battery`/`wifi` остались без префиксов — там имя описывает действие, а бэкенд (`upower`, `nmcli`) указан в шапке.
- [x] **Wi-Fi — один скрипт на обе сессии.** `local/bin/wifi {rofi|wofi}`: в BSPWM — `rofi` + `alacritty`, в Sway — `wofi` + `foot`; выбираются одним `case`, без копий. Таблица интерфейсов по hostname убрана (`nmcli` сам выбирает адаптер), список сетей — `󰤨 | SSID` (`nmcli -t --escape no -f SIGNAL,SSID` + `read` с `IFS=:`, иконка из `signal_icon`, срезает её `${SSID#*| }`); хотспот выключается `nmcli connection down Hotspot`, а не перезагрузкой адаптера. `wofi-wifi` удалён; хоткеи зовут `wifi rofi` (Super+Alt+N) и `wifi wofi` (`$mod+Alt+N`), ПКМ по модулю сети в waybar — `wifi wofi`. ~100 строк вместо 301.
- [x] **Баги в скриптах (ревизия `local/bin`).** `vhost-remove`: имя домена валидируется, `rm -rf` не уходит за `/var/www/html` (ввод `..` отклоняется), из `/etc/hosts` удаляется только строка `127.0.0.1 <домен>` — прежний `sed "/домен/d"` вырезал комментарии и чужие записи. `vhost-add`: подсказка `vhost-remove` вместо `vhost-rm`, мёртвый `REAL_USER`/`REAL_HOME` убран в обоих. `mount-nas`: нет `chown` после `mount` (он трогал корень шары на сервере). `battery`: `fully-charged` (именно его отдаёт этот ноут — строка «Статус» пропадала), выбор `battery_BAT*` вместо первой `/battery_` (иначе ловится батарея мыши), заглушка при пустом выводе меню. `yacht`/`vllm-setup` позже удалены как неиспользуемые. `rice-check`: проверка картинок README видит `.webp` (была мёртвой). `openrgb-i2c-fix` и `sddm-avatar` не тронуты — см. «Отвергнуто».
- [x] **`nmtui` в палитре Tokyo Night** — `config/newt/colors` → `~/.config/newt/colors`, подключается `NEWT_COLORS_FILE` и `NMT_NEWT_COLORS_FILE` из `home/bashrc` и `config/fish/config.fish`. Стоковый newt рисует синие окна и красные кнопки, которые не ложатся на палитру райса; теперь цвета заданы именами ANSI (оттенки берутся из палитры терминала), фон — `default`, без подложки. Отдельно пришлось учесть две особенности libnewt: у компактных кнопок nmtui фокус красится цветом `button` (а не `actbutton`), иначе выделение было инвертировано; а собственные наборы nmtui (`badLabel`, `plainLabel`, `disabledButton`, `textboxWithBackground`) читает только `NMT_NEWT_COLORS_FILE` — без них оставались светлые плашки.
- [x] **Sway: запись экрана** — `sway-record` + `wf-recorder`: `Super + Shift + R` — весь экран, `Super + Shift + Alt + R` — область, повторное нажатие останавливает (mp4 закрывается по `SIGINT`). Клипы без звука — для записи со звуком OBS; позже VAAPI убран, всегда `libx264`.
- [x] **Скриншоты и записи — в системных каталогах.** Пути больше не хардкодятся по-английски: `screenshot`, `sway-screenshot` и `sway-record` спрашивают `xdg-user-dir PICTURES` / `VIDEOS`, поэтому при русской локали файлы ложатся в `~/Изображения/Screenshots` и `~/Видео/Screencasts`, при английской — в `~/Pictures/Screenshots` и `~/Videos/Screencasts`. Фолбэк (нет утилиты или каталог не настроен) — прежние `~/Screenshots` и `~/Videos/Screencasts`. `swappy` разворачивает `save_dir=$XDG_PICTURES_DIR/Screenshots`, переменную экспортирует `sway-screenshot annotate`.
- [x] **Sway: запись на мультимониторе и на ПК с двумя GPU** — `sway-record` передаёт монитор явно (`-o`): без него `wf-recorder` спрашивает номер выхода в терминале, а под хоткеем ввод-вывод перенаправлен, и на ПК с двумя экранами запись молча не стартовала (на ноутбуке выход один — потому и работало). Для `full` берётся выход с фокусом, для `region` — тот, куда попал угол области. VAAPI тогда искался по драйверу, а не по номеру; позже VAAPI убран целиком.
- [x] **Wofi: меню по тексту** — ширины подобраны под содержимое (8 px на символ): launcher 600×400, `powermenu` 340, `wifi` 440, `battery` 400, `wofi-clipboard` 860, `sway-cheatsheet` 960×650. Высота — `--lines`: пунктов + 1 (поле ввода), но не меньше 8; `wifi` до 16 строк, `clipboard` до 20; `dynamic_lines` без `lines` не работает. Высота cheatsheet оставляет запас под waybar (32 px) на 1366×768; на 1920×1080 размер тот же.
- [x] **Sway: редактор скриншотов** — `sway-screenshot annotate` + `swappy`: `Super + Shift + A` правит картинку из буфера после любого режима съёмки, сохраняет в подпапку `Screenshots` системного каталога изображений (`~/Изображения/Screenshots` при русской локали). Конфиг — `config/swappy/config`.
- [x] **Sway: история буфера** — `cliphist` + `wofi-clipboard` (`Super + Shift + V`): последние 100 записей, картинки, блоки кода любой длины. CopyQ остаётся в BSPWM.
- [x] **Скриншоты в README — WebP.** Пять актуальных снимков вместо девяти PNG, ссылки обновлены; старые blob'ы остаются в истории git, поэтому размер существующего клона не уменьшился.
- [x] **Релиз `v1.8.0`** — Sway как основная сессия, Waybar/Wofi/Mako/Foot/Swaylock, порталы, светлые темы Tokyo Night Day, btop/cava, запись/пометки/буфер.
- [x] **Релиз `v1.8.1`** — патч записи: на Intel полный экран пишется через `libx264`, звук — только с монитора активного выхода, фолбэк на микрофон убран.
- [x] **Релиз `v1.9.0`** — Sway на каждый день: единый набор меню на обе сессии, `theme on|off`, порталы, палитры терминалов, LAMP-стек, `rice-doc`, `docs/roi.md`. Заметки — в `RELEASE.md`.

- [x] **Sway: блокировка и OSD** — `config/swaylock` в стиле Tokyo Night (обои рабочего стола, синее кольцо при вводе, оранжевые символы, красный backspace). OSD громкости красится критериями mako (`[category=volume-*]`), потому что хинты `frcolor`/`hlcolor` mako не понимает; `wpctl-volume` остаётся общим с BSPWM.
- [x] **Sway: имена команд** — обвязка `sway-*` (`sway-cheatsheet`, `sway-display`, `sway-screenshot`, `sway-session`), меню на wofi — `wofi-clipboard` (`wofi-wifi`, `wofi-battery`, `wofi-powermenu` позже слиты в общие `wifi wofi`, `battery wofi`, `powermenu wofi`). Команды BSPWM не переименовывались. Позже убраны как переусложнение: `wofi-power-profile` (профиль питания переключает родной модуль `power-profiles-daemon` в waybar) и `sway-switch` (`Alt+Tab` со списком окон дублировал Sway).
- [x] **Rofi: фиксированные размеры** — проценты заменены на `em`: на 1920×1080 вид прежний, на 1366×768 и выше — тот же. После перехода на шрифт 10 меню поджаты под Polybar: launcher 36em, `battery` 24em, `wifi` 24em, `power-profile` 20em, `powermenu` 17em, `cheatsheet-bspwm` 62×36em (теги цветом фона, ширина по самой длинной строке), `dunst-history` 40×24em.
- [x] **Rofi: высота меню** — `fixed-height: true`, общий список 8 строк; в `dmenu` число строк передаётся по числу пунктов: `wifi` 5 (сети — до 12), `battery` — по числу строк upower, `powermenu` 4, `power-profile` 3. На Hyprland/XWayland без `fixed-height` dmenu схлопывался до строки ввода.
- [x] **Cava** — `config/cava/config`: 60 fps, `noise_reduction = 40` (резкий подъём и спад без дрожания), моно-спектр слева направо (низкие → высокие), градиент Tokyo Night по высоте, `noncurses` + `synchronized_sync` без мерцания. Пакет добавлен в `requirements/software.txt`.

- [x] **`rice-help`** — печатает команды из `local/bin` (описание из шапки файла, третья строка) и терминальные алиасы из `home/bashrc` (описание — комментарий в конце строки). Списки не хардкожены: новая команда или алиас с комментарием появляются сами. Алиас `rh`, фильтр — `rice-help <слово>` (ищет по обеим таблицам).
- [x] **Машинные команды в `local/bin`** — `start-llm`, `start-comfy`, `mount-nas`, `openrgb-i2c-fix`, `sddm-avatar`, `check-hardware`, `check-strawberry`. Быстрый запуск по умолчанию, установка/обслуживание — флагами, без интерактивных вопросов. Не переносились: `vhost-add` (уже есть), `create/delete-apache2-domain` (заменены `vhost-add`/`vhost-remove`), `run_comfyiu_v2` (байт-в-байт копия v1), установщик Nerd Font (дубль `install.sh`, там свежее). Позже удалены как неиспользуемые: `vllm-setup` и `yacht`.
- [x] **`rice-check`** — команда в `local/bin`: симлинки на репозиторий, команды и пути из `sxhkdrc`, `bash -n`, картинки README. Код возврата 0/1, запуск по требованию.

- [x] **Релиз `v1.7.0`** — аннотированный тег, `RELEASE.md` с заметками на двух языках (EN-блок, `---`, RU-блок), запись в whitelist `.gitignore`, порядок публикации в AGENTS.
- [x] **Eco-режим (PPD + Picom)** — реализован в `782477e`. `bspwmrc` выбирает `picom-eco.conf` при `power-saver`, `power-profile` перезапускает Picom при смене профиля через меню.
- [x] **Neovim** — AppImage в `~/.local/bin/nvim`, конфиг на `vim.pack`, Mason, Treesitter; neo-tree с фиксированной шириной 32 и открытием файлов справа; шпаргалка в `docs/nvim.md`.
- [x] **Vim** — `home/vimrc` без плагинов: подсветка синтаксиса и определение типов файлов, гибридная нумерация (абсолютный номер на строке курсора, относительные вокруг), постоянная история в `~/.vim/undo`, типы файлов для конфигов без расширения. `vim` добавлен в `apt.txt`.
- [x] **Единая тема** — GTK3/GTK4 (свой CSS поверх `Adwaita-dark`), Qt5/Qt6, GIMP 3, CopyQ, Telegram, Midnight Commander.
- [x] **Node.js без sudo** — `scripts/install-node.sh` (NodeSource LTS, prefix `~/.npm-global`).
- [x] **Команды в `~/.local/bin`** — `battery`, `cheatsheet-bspwm`, `dunst-history`, `powermenu`, `power-profile`, `screenshot`, `session-restart`, `wpctl-volume`, `wifi` перенесены из `config/sxhkd/scripts` и `config/polybar/scripts`; `link.sh`/`unlink.sh` линкуют их поштучно, PATH выставляют `xinitrc`/`xprofile`. В `config/sxhkd/scripts` остались только хоткей-хелперы (`flag.sh`, `to-preselect.sh`, `preselect-cancel-all.sh`).
- [x] **Промпт Bash в пресетах** — `home/bashrc` только выбирает файл по `BASH_PROMPT`; пресеты `tokyo-night` (Debian → папка → git → стрелка), `tokyo-night-minimal` (одна строка, без `git`) и `empty` (шаблон для своей темы) лежат в `config/bash/themes/`. Заголовок окна перенесён внутрь `prompt_command`, мёртвый блок `force_color_prompt` удалён.

---

## 🧱 План: дотфайлы по группам (common / BSPWM / Sway)

**Задача:** общие дотфайлы (шелл, редакторы, приложения) должны работать сами по
себе, без клонирования всего райса; BSPWM и Sway — ставиться и линковаться
независимо друг от друга. Сейчас `link.sh` линкует всё сразу, `install.sh`
читает один `apt.txt`, а стоковые приложения и оконники лежат в одной куче.

### Группы

| Группа | Что входит | Зачем отдельно |
|---|---|---|
| `common` | bash, fish, nvim, vim, alacritty, btop, cava, easyeffects, fastfetch, copyq (тема), newt, GTK, mc-скины, темы Telegram, общие команды и `docs/` | переносится на любую машину и DE, не тянет X11/Wayland-стек |
| `bspwm` | bspwm, sxhkd, polybar, picom, rofi, dunst, xinitrc, xprofile, Xresources, X11-команды | X11-сессия целиком |
| `sway` | sway, waybar, wofi, mako, foot, swaylock, портал wlr, `sway-*`, `wofi-clipboard` | Wayland-сессия целиком |
| вне групп | `wallpapers/`, `screenshots/` | данные, а не конфиг: нужны обеим сессиям или только README |

### Что куда

- **common — config:** `bash`, `fish`, `nvim`, `btop`, `cava`, `easyeffects`,
  `fastfetch`, `copyq`, `newt`, `alacritty`, `gtk-3.0`, `gtk-4.0`.
- **common — home:** `bashrc`, `vimrc`.
- **common — local/bin:** `rice-help`, `rice-doc`, `apt-fix`, `sys-check`,
  `check-hardware`, `mount-nas`, `vhost-add`, `vhost-remove`, `start-llm`,
  `start-comfy`, `openrgb-i2c-fix`, `bluetooth`, `unblock-bt`, `wifi`, `battery`,
  `powermenu`, `wpctl-volume`, `session-cleanup`, `gnome-settings`,
  `kde-migrate`, `sddm-avatar`, `lock-image`.
- **common — прочее:** `local/share/mc/skins`, `themes/telegram`, `docs/`,
  `system/etc/NetworkManager`, `system/etc/network`.
- **bspwm:** `config/{bspwm,sxhkd,polybar,picom,rofi,dunst}`,
  `home/{xinitrc,xprofile,Xresources}`,
  `local/bin/{cheatsheet-bspwm,rofi-clipboard,dunst-history,screenshot,session-restart,power-profile}`,
  `system/etc/X11`, `requirements/apt.txt` (X11-часть).
- **sway:** `config/{sway,waybar,wofi,mako,foot,swaylock}`,
  `local/bin/{sway-session,sway-display,sway-screenshot,sway-record,sway-cheatsheet,wofi-clipboard}`,
  `requirements/sway.txt`.
- **общее для обеих сессий:** `config/xdg-desktop-portal` линкуется целиком —
  `link.sh` умеет только каталоги, а generic-портал сам выбирает
  `<desktop>-portals.conf` по `XDG_CURRENT_DESKTOP`.

Зависимости между группами не прячем: `bspwm` и `sway` технически линкуются
без `common`, но тогда не будет промпта, алиасов и `docs/`. В README это
пишется одной строкой: «сессионная группа ставится поверх common».

### Этап 1 — профили в одном репозитории (без переноса файлов)

1. `profiles/{common,bspwm,sway}.list` — по одному пути на строку, `#` для
   комментариев. Формат повторяет структуру репозитория (`config/…`,
   `home/…`, `local/bin/…`), поэтому не нужен маппинг «источник → цель».
2. `scripts/link.sh [common|bspwm|sway|all]` — читает список и раскладывает по
   префиксу теми же четырьмя правилами, что уже есть (`config/` →
   `~/.config/`, `home/` → `~/.<имя>`, `local/bin/` → `~/.local/bin/`,
   `local/share/` → `~/.local/share/`). Без аргумента — `all`, поведение не
   меняется. `scripts/unlink.sh` принимает тот же аргумент.
3. `scripts/install.sh --profile …` — пакеты по группам: `common` →
   `requirements/common.txt` (шрифты, иконки, курсор, сеть, звук, git, fish,
   eza) + `software.txt` по желанию; `bspwm` → `requirements/bspwm.txt`
   (переименованный `apt.txt` без общих пакетов); `sway` → `sway.txt`.
   `apt-system.txt` остаётся общим.
4. `requirements/apt.txt` делится на `common.txt` и `bspwm.txt` — сейчас в нём
   смешаны шрифты, `network-manager` и `bspwm`/`picom`/`feh`.
5. `bspwm` и `sway` ссылаются на общий `config/xdg-desktop-portal`; повторная
   линковка того же каталога идемпотентна (`link_item` уже удаляет свой
   симлинк).

### Разлинковка по группам

Сейчас `unlink.sh` умеет только одно: пройти по `~/.config/*`, `home/`,
`local/bin/` и снести всё, что ведёт внутрь репозитория. Выбрать группу
нельзя, вернуть бэкап нельзя, и после него конфигов просто нет.

Предлагаемый интерфейс:

```bash
./scripts/unlink.sh                     # всё, как сейчас: скан ссылок в репо
./scripts/unlink.sh common              # только группа
./scripts/unlink.sh common sway         # несколько групп
./scripts/unlink.sh config/waybar       # один путь из списка
./scripts/unlink.sh --list              # показать, что будет удалено
./scripts/unlink.sh sway --dry-run
./scripts/unlink.sh sway --restore      # вернуть бэкапы вместо пустоты
./scripts/unlink.sh --restore --backup ~/.dotfiles-backup-20261201-192308
```

Как работает:

1. **Источник целей.** Без аргумента — скан, как сейчас (ловит и старые
   ссылки, которых уже нет в списках). С группой — `profiles/<группа>.list`,
   с путём — ровно этот путь.
2. **Один маппинг.** Путь `config/waybar` → `~/.config/waybar` считает общая
   функция `dest_for` из `scripts/lib.sh`; `link.sh` и `unlink.sh` используют
   её обе, чтобы цели не разъехались.
3. **Удаление только своих ссылок.** `[ -L "$dst" ]` и
   `readlink -f "$dst"` внутри `realpath "$DOTFILES"`. Реальный файл или
   каталог — `skipped`, не трогаем. Это уже так, менять не нужно.
4. **Общие пути.** `config/xdg-desktop-portal` есть и в `bspwm`, и в `sway`.
   При `unlink.sh sway` ссылка **остаётся**, если путь ещё заявлен в
   непрошеной группе, и печатается «shared with bspwm». Снять принудительно —
   `--force`. Без этого «удалил Sway» ломает порталы у BSPWM.
5. **Возврат бэкапов.** `--restore` ищет самый свежий
   `~/.dotfiles-backup-*`, где есть `$BACKUP$dst` (link.sh кладёт туда
   абсолютный путь), и возвращает файл, только если место свободно. Реальный
   файл поверх не пишется — `skipped` с предупреждением. `--backup DIR`
   выбирает бэкап вручную.
6. **Итог.** `removed / skipped / restored`, код 0 — если не было ошибок,
   1 — если что-то не удалось. `--dry-run` только печатает.

Варианты хранения состояния:

| | A: без состояния (рекомендую) | B: манифест | C: только скан |
|---|---|---|---|
| Выбор группы | по `profiles/*.list` | по записям `group` | нет |
| Общие пути | проверка по спискам | счётчик групп | нет |
| Возврат бэкапа | поиск по `~/.dotfiles-backup-*` | точный `backup_id` в записи | вручную |
| Два клона репозитория | не мешают друг другу | один state-файл на `$HOME` | не мешают |
| Новое состояние | нет | `~/.local/state/dotfiles/links.tsv` | нет |
| Ловит устаревшие ссылки | да, если без аргумента | да, если запись осталась | да |

Вариант B (`~/.local/state/dotfiles/links.tsv`, строки
`group<TAB>dst<TAB>src<TAB>backup`) точнее, но заводит состояние, которое
стареет: ссылку удалили руками, репозиторий переехал, появился второй клон.
Для трёх групп это лишняя сущность. Возвращаться к манифесту, только если
общих путей станет много и проверка по спискам перестанет быть надёжной.

Что сознательно **не** делает `unlink.sh`:

- не откатывает `gsettings` (`Adwaita-dark`, `prefer-dark`) и Flatpak
  override'ы — это пользовательские настройки, а не симлинки; для отката нужен
  отдельный `--reset-theme`, и только по явному запросу;
- не удаляет `system/`-правки — это `scripts/system.sh` из плана выше;
- не чистит `~/.local/bin` от чужих файлов (`nvim`, `tree-sitter`, `zed`) и не
  удаляет опустевшие каталоги;
- не запускается от root: `$HOME` тогда не тот, и «свои» ссылки не найдутся
  (проверка `EUID` с подсказкой).

Проверка разлинковки:

- `unlink.sh --list` на текущей машине показывает ровно то, что стоит,
  без реальных файлов;
- `unlink.sh sway --dry-run` не трогает `~/.config/xdg-desktop-portal`;
- `unlink.sh sway --restore` возвращает старый `wofi` из бэкапа и не
  перезаписывает реальный файл;
- повторный запуск ничего не удаляет и возвращает 0.

### Этап 2 — «только common» без полного клона

Профили решают только половину: линкуются выбранные файлы, но клон остаётся
полным — ~25 МБ рабочего дерева (20 МБ обои, 2,5 МБ скриншоты) плюс ~78 МБ
`.git`, итого ~100 МБ. Если важны именно мегабайты, нужен неполный клон.

Вариант — тонкий клон через sparse-checkout, без второго репозитория:

```bash
git clone --filter=blob:none --sparse \
    git@github.com:machineslego-wq/BSPWM-machineslego.git rice-common
cd rice-common
git sparse-checkout set config/bash config/fish config/nvim config/alacritty \
    config/btop config/cava config/easyeffects config/fastfetch config/copyq \
    config/newt config/gtk-3.0 config/gtk-4.0 home docs local/bin \
    local/share/mc requirements profiles scripts
./scripts/link.sh common
```

Скачивается ~1,4 МБ файлов common плюс метаданные: обои, скриншоты и старые
блобы картинок не приходят вообще — `--filter=blob:none` тянет файл только
когда он нужен. Позже набор расширяется без переклонирования:
`git sparse-checkout add wallpapers`.

Оговорки: нужен git ≥ 2.25 (в Debian 13 есть); `git log -p` по старым
коммитам дозагружает блобы из сети; клон без сети неполный. Повседневные
`edit`/`commit`/`push` не страдают.

| Что | Профили | Профили + sparse |
|---|---|---|
| Что линкуется | выбранная группа | выбранная группа |
| Рабочее дерево | ~25 МБ (все обои и скриншоты) | ~1,4 МБ (только common) |
| `.git` | ~78 МБ | метаданные + блобы по требованию |
| Требования | — | git ≥ 2.25, сеть для старых блобов |

В README — короткий блок «Только общие дотфайлы» с этой командой и оговоркой,
что она требует `--filter=blob:none` (старый git скачает всё).

Отдельный репозиторий `dotfiles-common` — **не сейчас**: два репозитория надо
синхронизировать вручную или через `git subtree split`, а палитра и так
продублирована в 15 файлах. Возвращаться, только если common понадобится
внешним людям.

### Ограничения

- `home/bashrc` и `config/fish/config.fish` ссылаются на
  `config/bash/themes/` и `config/composer`; внутри `common` пути не меняются,
  поэтому переносить файлы не требуется.
- `docs/` описывает обе сессии — остаётся в `common` целиком (108 КБ), делить
  по группам невыгодно.
- `wallpapers/` нужны `bspwmrc` и `sway-display` по абсолютному пути; в
  профили они не входят, thin-clone common их не получит — это ожидаемо.
- `link.sh` линкует каталоги целиком, поэтому `gtk-3.0` и
  `xdg-desktop-portal` делятся только на уровне каталога, не файла.
- `power-profile`, `bluetooth` и `dunst-history` остаются в `bspwm`: они
  перезапускают Picom/Polybar или читают dunst. Sway-аналог профиля питания —
  стоковый модуль waybar.

### Проверка

- `bash -n scripts/link.sh scripts/unlink.sh scripts/install.sh`.
- `./scripts/link.sh common` на чистом `HOME` в контейнере: линкуется ровно
  список, `~/.config/bspwm` не появляется.
- `./scripts/link.sh all` даёт тот же набор симлинков, что сейчас (сверить
  `git status` и `ls -l ~/.config`).
- Профили не ломают `install.sh` без аргумента — он остаётся «всё сразу».

---

## 🧰 План: упростить установщик и убрать `system/`

**Задача:** `install.sh` — 209 строк и четыре фазы, из них две последние
(копирование `system/**` в `/etc` и запись конфига крышки heredoc'ом) делают
одно и то же разными способами. Папка `system/` — три файла, каждый из которых
либо сток, либо одна строка, либо обычный drop-in. Свести системные правки в
один одноразовый скрипт, а `system/` убрать из репозитория.

### Инвентаризация `system/`

| Файл | Что внутри | Вердикт |
|---|---|---|
| `etc/network/interfaces` | сток Debian: `source interfaces.d/*` + loopback | **удалить, не трогать**: копия ничего не меняет, а локальные правки затирает |
| `etc/NetworkManager/NetworkManager.conf` | весь файл ради `[ifupdown] managed=true` | **drop-in** `/etc/NetworkManager/conf.d/90-ifupdown-managed.conf` |
| `etc/X11/xorg.conf.d/30-touchpad.conf` | libinput: tap, natural scroll, dwt, clickfinger | **писать heredoc'ом**, только X11/BSPWM |
| `10-lid-suspend.conf` | уже heredoc внутри `install.sh` | **перенести** в новый скрипт |

Итог: из трёх файлов два не нужно копировать вообще, третий — обычный
drop-in, который пишется одной командой. Механизм «дерево `system/` →
`cp` в `/etc`» себя не оправдывает.

### Вариант A — `scripts/system.sh` (рекомендую)

Один одноразовый скрипт, как `install-node.sh` или `install-lamp.sh`:

```bash
./scripts/system.sh --all          # touchpad + NetworkManager + крышка
./scripts/system.sh --touchpad     # только X11-тачпад
./scripts/system.sh --network      # только drop-in NM
./scripts/system.sh --lid          # только сон по крышке
./scripts/system.sh --dry-run      # показать, что будет записано
```

- Каждое действие идемпотентно: сначала сравнивает содержимое, пишет только
  при отличии; существующий файл уходит в
  `/etc/dotfiles-backup-<дата>/<путь>`.
- `--network` кладёт drop-in и делает `systemctl reload NetworkManager`;
  `--lid` — `systemctl kill -s HUP systemd-logind`; `--touchpad` сообщает, что
  нужен перезапуск X.
- `--touchpad` имеет смысл только для X11: под Sway тап и natural scroll уже
  в `config/sway/config` (`input "type:touchpad"`).
- `install.sh` теряет секции 2.3 и 2.4 (~55 строк) и в конце зовёт
  `sudo "$DOTFILES/scripts/system.sh" --all`. Скрипт при этом остаётся
  запускаемым отдельно — это и есть «одноразовый запуск по требованию».

**Плюсы:** минус папка, минус два способа делать одно и то же, установщик
короче на четверть, системные правки можно применять без переустановки.
**Минусы:** нужно аккуратно перенести бэкапы и проверку «файл уже такой же».

### Вариант B — установщик-диспетчер и роли

`scripts/install.sh {base|bspwm|sway|system|all}`, каждая роль — отдельный
файл в `scripts/roles/`, общие функции — `scripts/lib.sh`
(`apt_install`, `read_list`, `backup_file`, `write_file`).

- Совпадает с профилями из плана выше: роль = профиль + пакеты + системные
  правки.
- `install.sh` становится тонким (~80 строк), но файлов больше.
- `install-sway.sh` вливается в `roles/sway.sh`, `requirements/sway.txt`
  остаётся.

**Плюсы:** каждая группа ставится одной командой, логика не дублируется.
**Минусы:** больше сущностей; для «просто поставить всё» — лишний слой.

### Вариант C — один `scripts/setup.sh` с флагами

Всё в одной точке входа: `setup.sh --system --sway --extra`, `install-sway.sh`,
`install-node.sh` и `install-laravel.sh` подключаются как функции.

**Плюсы:** одна команда и один файл.
**Минусы:** 300+ строк, которые надо читать целиком; самостоятельные
установщики (`install-lamp.sh`, `install-laravel.sh`) уже нормально работают
отдельно — ломать их ради единообразия невыгодно.

### Сравнение

| | A: `system.sh` | B: диспетчер + роли | C: один `setup.sh` |
|---|---|---|---|
| `system/` удаляется | да | да | да |
| install.sh | ~150 строк | ~80 строк | нет install.sh |
| Новых файлов | 1 | 4–5 | 1 большой |
| Совпадает с профилями | частично | полностью | полностью |
| Риск сломать текущую установку | низкий | средний | высокий |

**Рекомендация:** A сейчас, B — вместе с профилями (Этап 1 плана выше), если
после разбиения `install.sh` всё ещё будет мешать. C не делать.

### Предлагаемая структура (A + профили)

```text
scripts/
├── install.sh          # аргументы, порядок фаз, вызов link.sh и system.sh
├── lib.sh              # read_list, apt_install, backup_file, write_file
├── system.sh           # /etc: touchpad, NetworkManager drop-in, крышка
├── link.sh   unlink.sh
├── install-sway.sh  install-node.sh  install-laravel.sh  install-lamp.sh
└── software.sh
profiles/
├── common.list  bspwm.list  sway.list
requirements/
├── common.txt  bspwm.txt  sway.txt  apt-system.txt  software.txt
```

`system/` в репозитории не остаётся: содержимое живёт в heredoc'ах
`system.sh`, история файлов — в git.

### Порядок работ (не сейчас)

1. `git rm -r system/`, убрать `!/system/` из `.gitignore`.
2. Написать `scripts/system.sh` с `--dry-run` и бэкапом.
3. Вынести из `install.sh` секции 2.3–2.4, оставить вызов скрипта.
4. Обновить `README.md`, `README.ru.md` (раздел про `system/**`),
   `AGENTS.md` (карта, «Что где менять»).
5. Проверить: `bash -n`, `system.sh --dry-run`, повторный запуск (второй раз
   ничего не пишет), `git status` без сгенерированного.

### Риски

- `/etc/network/interfaces` намеренно не трогаем: если на машине он был
  изменён, наша копия это затирала. Это исправление, а не потеря.
- Drop-in NetworkManager применяется после `systemctl reload NetworkManager`;
  без перезагрузки `managed=true` не вступит в силу.
- `xorg.conf.d` читается только при старте X — скрипт должен сказать об этом,
  а не делать вид, что всё применилось.
- Под Sway файл тачпада не нужен, но безвреден: он влияет только на X11 и
  XWayland.
- Бэкап `/etc/dotfiles-backup-*` остаётся прежним контрактом — путь и формат
  не меняются.

---

## 🧹 План упрощения поддержки

Принцип: **скрипты — код, темы — данные с чужим контрактом.** У CLI-скриптов интерфейс стабилен (POSIX, команды), их написал и забыл. У темы контракт внешний: Adwaita и gnome-shell меняют селекторы и CSS-переменные каждые полгода. Поэтому упрощаем не скрипты, а поверхность темы и убираем дубли.

### 0. Быстрая уборка (без риска, один вечер)
- Удалить `local/bin/check-strawberry`, если диагностика Qt-иконок больше не нужна.
- Оставить 1–2 пресета EasyEffects вместо пяти (6 484 строки JSON).
- Убрать дубль `gtk-font-name` в `config/gtk-3.0/settings.ini`.

### 1. Заморозить тему, а не развивать
- GTK3/GTK4 CSS и Qt-палитры считать замороженными: новые приложения и косметика — не повод их трогать.
- Правки темы — только при поломке после обновления GNOME/Debian, не «для красоты».
- Тема — `config/gtk-3.0/gtk.css`, `config/gtk-4.0/gtk.css` и палитры `config/qt5ct|qt6ct`. Shell-тема удалена как самая дорогая в поддержке; её полный вариант сохранён в ветке `themes-full`.
- Остальные палитры (konsole, telegram, mc, btop, cava, nvim, copyq, GIMP) — «сопутствующие»: не синхронизировать при каждой правке, менять по необходимости.

### 2. Не заводить новых источников палитры
- Генератор палитры не отвергнут навсегда, а отложен: план и цифры — в разделе «План: генератор палитры (шаблоны)». Условие запуска — 6+ смен темы или вторая полноценная тема.
- Пока источник палитры — сами конфиги; дубли принимаем осознанно, смена акцента = правки в 15 компонентах.

### 3. Сессии и переключатели
- Переключателя тем нет: GTK и Qt не кастомизируются (стоковая `Adwaita-dark`, `color-scheme=prefer-dark`, Qt через `gtk3`), `theme on|off` удалён в 2.0. В GNOME shell — стоковый, всегда тёмный.
- Дубли `PATH`/курсора/`XDG_MENU_PREFIX` в `xinitrc`/`xprofile`/`sway-session` оставить: они короткие и стабильные, дробление добавит связей.

### 4. Проверки
- Перед коммитом: `rice-check`, `bash -n` для скриптов, `sway -C`, `foot -C` (уже есть).
- Чек-лист после апгрейда Debian/GNOME: путь импорта `gnome-shell-*.css`, панель, меню, шторка, dash, календарь. Если что-то посерело — вернуть одно правило, а не переписывать тему.

### 5. Приоритет новых фич
- Сначала скрипты/CLI — их поддержка дешёвая. Темы и «райс» — только по явной просьбе.

## ❌ Отвергнуто (оставлено для истории)

- **Shell-тема (gnome-shell.css)** — удалена из `main` как самое дорогое в поддержке (смена селекторов каждый major GNOME). Панель и меню — стоковые: Shell в GNOME 48 всегда тёмный, Style меняет только приложения. GTK3/GTK4-темы и палитры qt5ct/qt6ct оставлены. Полный набор вместе с shell-темой сохранён в ветке `themes-full`; вернуть можно `git checkout themes-full -- local/share/themes`.

- **Тема Firefox аддоном (WebExtension)** — тема ставится только с подписью AMO: ESR принимает лишь подписанные расширения, `xpinstall.signatures.required=false` в ESR игнорируется, а `about:debugging` грузит `.xpi` до перезапуска. Держать её в репозитории — мёртвый артефакт, поэтому `themes/firefox/` удалён. Если тема понадобится: `userChrome.css` (без подписи, но правится под версии Firefox) или готовая тема с AMO.

Решения, которые были обдуманы и **сознательно отброшены**. Здесь, чтобы не возвращаться к ним через полгода и не начинать заново.

- **Quickshell вместо waybar/wofi** — проверяли на Sway: свой QML-бар и меню против готовых waybar, wofi и скриптов. Отдельные утилиты выиграли по переносимости и стоимости, релиза Quickshell ждать долго. Исходники остались в `config/quickshell` как архив; не подключать и не развивать без явной просьбы.
- **Обобщение hardware-скриптов** (`openrgb-i2c-fix`, `sddm-avatar`) — не нужно. Оба живут только на ПК `lamer-deb` и запускаются один раз: `openrgb-i2c-fix` там грузит Intel-модуль `i2c-i801`, аватар ставится одной командой. Ветка под AMD (`i2c-piix4`) и флаги рестарта SDDM — обобщение ради другого железа, где эти команды не запускаются. Такие скрипты остаются машинно-специфичными (см. «Персонализация» в AGENTS).
- **Темы (dark / light)** — слишком много файлов, слишком много связей (симлинк + include в 4 конфига + скрипт + перезапуск 2 демонов). Пробовал, отказался. Стоимость поддержки выше пользы. Светлые GTK3/GTK4- и Qt-палитры (`gtk-light.css`, `tokyo-night-day.conf`) добавлялись и затем удалены из `main`; в `docs/themes.md` зафиксировано, что светлых вариантов нет.
- **Генератор шпаргалок (TSV → рендер) и автопроверка prose в `rice-check`** — не нужны. Шпаргалки остаются ручными данными с иконками: генератор выносил рендер на горячий путь, требовал ручной подгонки ширин под Nerd Font-глифы и не давал ничего, кроме единого TSV. Проверка ловила только наличие комбинации, не текст, и не покрывала README/AGENTS.
- **Прозрачность (on / off)** — зависела от тем. Тем нет — фичи нет.
- **Скрипт-выборщик обоев** (`wallpaper.sh` через Rofi) — заменён двумя статичными вызовами `feh` в `bspwmrc`. Сменить обои = отредактировать одну строку.
- **Авто-тема по времени суток** — зависела от тем.
- **Тема из обоев** (`matugen` / `pywal`) — слишком сложно для личного сетапа. Палитра Tokyo Night фиксированная, генерация не нужна.
- **rewaita / автогенерация GTK-темы** — пробовали (`3a5e1ad`), откатили. Красит аккуратно, но багов и расхождений больше, чем в своём `gtk.css` поверх `Adwaita-dark`. Не возвращать без просьбы.
- **Своя тема и плагины для Vim** — не нужны. Палитра терминала (Alacritty) уже Tokyo Night, отдельный colorscheme дублировал бы цвета; всё «умное» (LSP, сайдбар, автодополнение) живёт в Neovim, а Vim остаётся стоковым редактором для правки конфигов.
- **Рамка плавающих окон** (толще и/или светлее фона) — пробовали и откатили. Sway умеет менять только толщину (`default_floating_border pixel 4` + цепочка `$mod+s`: `floating toggle; [floating] border pixel 4; [tiling] border pixel 2`), а цвет — только общий: `client.*` задаются по состоянию фокуса сразу для всех окон, поэтому «ободок» `#24283b` перекрашивал ещё и разделители тайлов. Но главное — геометрия: у GTK4/libadwaita-приложений скругления рисует сам клиент, а Sway обводит прямоугольник окна целиком. Приложение этот прямоугольник не заполняет, и в углах остаются прозрачные треугольники — получается квадратная рамка вокруг скруглённого окна. Выглядит плохо, поэтому рамку плавающих не делаем и к настройке не возвращаемся.
- **Тень у wofi** — пробовали и откатили. Тень рисуется, но «легко отличить от терминала» не выходит: фон панели и фон foot — один `#1a1b26`, тень только темнит текст вокруг, и это всё, что она даёт. Цена при этом — костыль с `margin`. wofi — layer-surface, поэтому композитор тень не рисует (стоковый Sway не умеет вообще, `swayfx` — только для окон/views), тень делает GTK внутри своего буфера, а `box-shadow` обрезается краем поверхности: место под размытие даёт только `margin` у `#outer-box` (поверхность растёт, панель остаётся прежнего размера). Рабочий вариант: `margin: 0 44px 44px 0` + `box-shadow: 0 8px 16px 2px rgba(0, 0, 0, 0.9)`. Margin асимметричный, потому что wofi ставит поверхность по `(экран − width)/2`: симметричный margin сдвигает меню ровно на свою величину вправо-вниз (24 px при 24 px), а запас справа/снизу панель не двигает — левый верхний угол поверхности совпадает с панелью. Размытие тянется примерно `2×blur + spread` (у `16px 2px` это ~44 px), при меньшем запасе на краю поверхности остаётся резкая обрезанная полоса. Если возвращаться — не через margin: дешевле и заметнее светлее фон панели (`#1f2335`) или акцентное кольцо `0 0 0 1px`; `--xoffset/--yoffset` не годятся, они переводят `location` в `top_left` с абсолютной позицией, а ширина у каждого меню своя. `style.css` читается при каждом запуске, перезапуск для проверки не нужен.
- **Новый `sway-maximize` ради «воздуха»** — переусложнение: просили поиграться с зазорами, а не делать новую команду и хоткей. Для оформления хватает `gaps` в Sway и `margin`/`border-radius` в waybar; скрипты, команды и вторые хоткеи под это не добавлять.

---

## 🐛 Известные ограничения (принято)

Не баги, а осознанные компромиссы. Живут здесь, чтобы не заводить на них issues.

- **Dunst: второе+ уведомление появляется без анимации.** Конфликт Picom `geometry` с логикой стека Dunst.
- **`window-height` не парсится с унарным минусом.** Пишем `"0 - window-height"` вручную в `picom.conf`.
- **Celeron N4120: профиль `performance` в PPD недоступен.** Только `balanced` и `power-saver`.
- **Dunst показывает уведомления только на мониторе `0`** (`monitor = 0` в `dunstrc`). На мультимониторном ПК это основной экран.
- **Обои привязаны к каталогу клона.** Пути в `bspwmrc` — `$HOME/BSPWM-machineslego/wallpapers/`.
- **Vim — без плагинов.** В `~/.vimrc` только настройки и подсветка: нет LSP, дерева файлов и автодополнения — для этого есть Neovim. Файлы с расширением (`*.yaml`, `*.json`, `*.toml`, `*.css` и т.д.) Vim определяет сам, а имена без расширения (`sxhkdrc`, `bspwmrc`, `dunstrc` и т.п.) перечислены в `augroup dotfiles` вручную.
- **cliphist режет превью по байтам и может разрезать UTF-8.** `wofi-clipboard` прогоняет список через `iconv -f UTF-8 -t UTF-8 -c`; вместе с глобальным `allow_markup=false` это убирает Pango-предупреждения.
