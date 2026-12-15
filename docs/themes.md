# Палитра

Проект **не** использует стоковую палитру Tokyo Night как единственную.
Это сборник: база и большинство цветов берутся из Tokyo Night и её
вариантов (Night, Storm, Moon, Day), а часть оттенков — свои.
Тёмный вариант остаётся основным Tokyo Night, светлый — Tokyo Night Day.

## Где палитра живёт

Цвета и оформление живут у статических конфигов приложений: kitty, foot,
alacritty, bash, fish, bspwm, sway, swaylock, wofi, rofi, waybar, polybar,
mako, dunst, nvim, cava, fastfetch, btop и в шпаргалках/`wpctl-volume`.
Плюс сопутствующие темы, которые не про Sway-UI: Midnight Commander,
CopyQ, Telegram, newt. Telegram и MC переключаются отдельно, не `theme`.

Каждый файл с палитрой лежит в двух полных вариантах:

```
themes/desktop/dark/   — Tokyo Night, поведение по умолчанию
themes/desktop/light/  — Tokyo Night Day
themes/current         — симлинк desktop/dark или desktop/light (не в git)
```

В `config/` и `local/bin/` остались привычные пути, но это симлинки на
`themes/current/...`. Поэтому `~/.config/<pkg>` по-прежнему ссылается на
каталог репозитория, а `local/bin/theme` меняет один симлинк
`themes/current` атомарно. `scripts/link.sh` создаёт `themes/current` с
`desktop/dark`, если его нет (например, после `git clean -fdx`).

Это сознательно **не** `include`/`@import`: у части приложений include
ведёт себя нестабильно, а полные файлы предсказуемо читаются всеми
версиями. При правке палитры меняем оба варианта.

GTK и Qt не перекрашиваются своим CSS: тема и `color-scheme` задаются
штатными настройками (`gsettings`, `settings.ini`) на стоковых
`Adwaita`/`Adwaita-dark` и `Papirus`/`Papirus-Dark`. Qt следует за GTK
через `QT_QPA_PLATFORMTHEME=gtk3` (см. `AGENTS.md`).

## Из чего собрано

| Слой | Цвета | Источник |
|---|---|---|
| Фон, основной | `#1a1b26` | Night |
| Фон, глубокий | `#16161e`, `#0c0e14` | Night |
| Поверхности | `#1f2335`, `#24283b` | Storm |
| Highlight | `#292e42` | Night / Storm |
| Hover | `#2f334d` | Moon |
| Текст | `#c0caf5`, `#a9b1d6`, `#565f89` | Tokyo Night |
| Синий акцент | `#7aa2f7` | Tokyo Night |
| Оранжевый акцент | `#ff9e64` | Tokyo Night |
| Фиолетовый | `#bb9af7` | Tokyo Night |
| Cyan | `#7dcfff` | Tokyo Night |
| Зелёный | `#9ece6a` | Tokyo Night |
| Жёлтый | `#e0af68` | Tokyo Night |
| Красный | `#f7768e`, `#db4b4b` | Tokyo Night |
| Свои производные | `#6b8dd6` (рамка), `#33467c` (выделение), `#4a3e68` (git), `#1c305b` (mako), `#9db8e8` (KDE focus) | кастом |

Светлый вариант собран из Tokyo Night Day и светлой темы Telegram:

| Слой | Цвета | Источник |
|---|---|---|
| Фон, основной | `#e1e2e7` | Day / Telegram light |
| Фон, глубокий | `#d0d5e3` | производная |
| Поверхности | `#d9dde8`, `#f4f5f9` | производные |
| Highlight | `#c9cfdc` | Day / Telegram light |
| Hover / выделение | `#dfe2eb`, `#d4def2` | Telegram light |
| Текст | `#3760bf`, `#6172b0`, `#848cb5` | Day / Telegram light |
| Синий акцент | `#2b6fd4` | Telegram light |
| Фиолетовый | `#7847bd` | Day / Telegram light |
| Голубой | `#00688a` | Day / Telegram light |
| Зелёный | `#4c652f` | Day / Telegram light |
| Жёлтый | `#8c6c3e` | Day / Telegram light |
| Оранжевый | `#b15c00` | Day / Telegram light |
| Красный | `#bb2947`, `#a61b3a` | Day / Telegram light |
| Свои производные | `#3b6bb0` (рамка), `#b8bfd4` (разделитель), `#118c74` (teal), `#6b3aa8` (глубокий фиолетовый) | производные |

## Акценты по приложениям

- **Система** (панели, терминалы, launcher'ы, рамки окон): синий
  `#7aa2f7`. На него смотришь дольше всего — глаза не устают.
- **Telegram**: синий `#7aa2f7` — сток Tokyo Night. Выделенные сообщения —
  фиолетовый `#bb9af7`, галочки доставки и прочтения — синий `#7aa2f7`,
  счётчики непрочитанных в списке чатов — тоже синий.
- **Obsidian**: оранжевый `#ff9e64` — тёплый контраст к холодному
  синему интерфейсу, чтобы акцент не сливался с системой.
- **Семантика** общая: зелёный `#9ece6a` (онлайн/успех), жёлтый
  `#e0af68` (предупреждение), красный `#f7768e` (ошибка), фиолетовый
  `#bb9af7` (вторичный), cyan `#7dcfff` (ссылки/инфо).

## Telegram: обои в теме

- `themes/telegram/*.attheme` — Android. Обои вшиты в файл: строка `WPS` +
  JPEG после неё, высокие `1080x1920`: тёмная — `tokyo-night-girl-portrait`,
  светлая — day-версия.
- `themes/telegram/*.tdesktop-theme` — Telegram Desktop. ZIP с
  `colors.tdesktop-theme` и широким `background.jpg` `1920x1080`: тёмная —
  `tokyo-night-girl-landscape`, светлая — day-версия.
- `themes/telegram/*.tdesktop-palette` — только цвета, без обоев; удобно
  для правки палитры.

После изменения темы её нужно импортировать в Telegram заново.

## Скругления и анимации

Подход разный, потому что разный композитор.

**BSPWM/X11.** Скругления, тени и анимации делает Picom:
`corner-radius = 15`, `round-borders = 15`, `shadow = true`, `fading`
и правила `animations` для Dunst, Telegram и Firefox. Поэтому окна
скругляются по-настоящему, а панель остаётся прямоугольной
(`corner-radius = 0` для Polybar). В `picom-eco.conf` (профиль
`power-saver`) тени, `fading` и анимации выключены — остаётся только
радиус 15, это дешёвая часть.

**Sway/Wayland.** Sway и wlroots не умеют ни скруглений, ни анимаций,
ни blur: апстрим такие патчи не принимает (для этого есть отдельные
форки вроде swayfx). Композитор рисует прямоугольные поверхности и
прямоугольную рамку `pixel 2`. GTK4/libadwaita-приложения при этом
сами скругляют содержимое внутри своего прямоугольника — если сделать
окно плавающим, в углах видны прозрачные треугольники, а рамка Sway
обводит прямоугольник целиком.

Поэтому в Sway:
- окна по умолчанию тайлятся на всю площадь (`gaps inner/outer 0`),
  острые углы окон просто не видны; «парящих» окон по умолчанию нет;
- плавающим окнам не увеличиваем рамку и не пытаемся красить углы:
  опыт с `default_floating_border pixel 4` откатили (см. `TODO.md`,
  «Отвергнуто»);
- у интерфейса (waybar, mako, wofi) — радиус 12–15 px: waybar и wofi
  дают 15 px на окно/островки и 10 px на поля и строки, mako — 12 px;
  окна при этом остаются тайловыми и прямоугольными;
- панель waybar непрозрачная, скруглены только островки.

Итог: в BSPWM скругления — часть композитора; в Sway — свойство
самих приложений плюс минимальная геометрия UI, а не окон.

## Светлая тема

Переключатель — `theme` в `local/bin`:

```bash
theme                 # меню: wofi в Sway, rofi в X11/BSPWM
theme rofi            # меню с явным лаунчером
theme wofi
theme dark|light      # переключить без меню
theme toggle          # на противоположную
theme status          # текущая тема: dark или light
```

После смены `themes/current` команда:

- выставляет GTK и курсор штатными `gsettings`: тёмная — `Adwaita-dark` /
  `color-scheme=prefer-dark` / `Papirus-Dark`, светлая — `Adwaita` /
  `color-scheme=default` / `Papirus`; `settings.ini` в вариантах тоже
  обновлён, Qt следует за GTK через `gtk3`;
- перекрашивает рамки Sway командами `swaymsg` и BSPWM через `bspc`
  из актуального конфига, без полного `reload`/перезапуска сессии;
- перезапускает только **запущенные** сервисы: `waybar` и `polybar`
  поднимаются заново, `mako` и `dunst` перечитывают конфиг
  (`makoctl reload` / `dunstctl reload`, с запасным перезапуском);
  если сервис не запущен, он не стартует;
- не убивает терминалы, nvim, fish/bash и открытые приложения: они
  подхватят новую палитру при следующем запуске (GTK-приложения,
  читающие `color-scheme`, обновляются на лету, насколько умеет апп).

Тему Telegram (`themes/telegram/tokyo-night-light.*`) и скин Midnight
Commander по-прежнему выбирают отдельно — в `theme` они не входят.
Новая палитра добавляется так: положить файл в оба каталога
`themes/desktop/{dark,light}` по тому же относительному пути и заменить
файл в `config/` (или `local/bin/`) на симлинк
`../../themes/current/<путь>` (глубина `../` — по месту файла).

## Важно

Это осознанный гибрид, а не «недоделанный сток». Не возвращать
оранжевый акцент в Telegram: там всё на синем, включая счётчики
непрочитанных. Obsidian остаётся оранжевым.
Storm-оттенки (`#1f2335`, `#24283b`) в тёмной теме не убирать без
явной просьбы; светлая тема — Day, её цвета не подменять на сток
без просьбы.
