# BSPWM-machineslego

[English](./README.md) | **Русский**

Дотфайлы для Debian 13 (Trixie): BSPWM/X11 и Sway/Wayland в палитре Tokyo Night.

> Это личный сетап, а не универсальный конфиг. Имена мониторов, hostname, пути к обоям и часть пакетов заточены под мои машины. Форкать можно, но адаптация под себя — на форкающем.

## Скриншоты

| BSPWM/X11 | Sway/Wayland |
|---|---|
| ![BSPWM](screenshots/bspwm.webp) | ![Sway](screenshots/sway.webp) |

## Что внутри

- **Две сессии:** Sway — основная, BSPWM — рабочая запасная.
- **Общие дотфайлы:** bash, fish, nvim (AstroNvim), foot, alacritty, yazi, GTK, btop, cava, fastfetch.
- **Команды по требованию:** `local/bin` — `wifi`, `battery`, `powermenu`, `theme`, `clipboard`, `zapret`, `sway-*`, `wpctl-volume` и другие.
- **Установщики:** `scripts/install-*.sh` для Wine, Yazi, zram, Cockpit, принтера, npm и сессий в дисплей-менеджере.
- **Две темы:** Tokyo Night и Tokyo Night Day через `theme`; GTK и Qt — стоковые (`Adwaita` / `Adwaita-dark`), переключение штатными настройками, без своих CSS и палитр.

## Требования

Debian 13, `git`, `sudo`, интернет для первой установки.

## Установка

```bash
git clone https://github.com/machineslego-wq/BSPWM-machineslego ~/BSPWM-machineslego
cd ~/BSPWM-machineslego
./scripts/install.sh --sway     # или --bspwm, или --common
```

- `--common` — шелл, редакторы, приложения, GTK, без оконника.
- `--bspwm` / `--sway` — common + конфиги своей сессии.
- Интерактивное меню: `./dotfiles-manager.sh` — выбрать действие с одного экрана.
- `install.sh` сначала линкует конфиги, затем одной командой ставит пакеты через `sudo apt`.
- Только конфиги: `./scripts/link.sh [common|bspwm|sway|all]`.
- Сессии Sway/BSPWM: `./scripts/install-session.sh --sway|--bspwm|--both` добавляют пункт в дисплей-менеджер (LightDM, GDM3, SDDM); выбирай пункт `(…-session)`. `startx` использует ту же обёртку.
- Обновление: `git pull && ./scripts/link.sh all`.
- Миграция старой раскладки: `./scripts/migrate.sh` (сначала можно `--dry-run`); сохраняет состояние Fish/Tide и локальные данные GIMP/qt6ct.
- Откат: `./scripts/unlink.sh`; старые файлы — в `~/.dotfiles-backup-*`.

## Горячие клавиши

| Клавиши | Действие |
|---|---|
| `Super + Return` | терминал (foot в Sway, alacritty в BSPWM) |
| `Super + Alt + Return` | второй терминал: kitty (nvim/Yazi с картинками) |
| `Super + D` | лаунчер (wofi/rofi) |
| `Super + /` | полная шпаргалка |
| `Super + W` | закрыть окно |
| `Super + Shift + W` | убить процесс активного окна |
| `Super + 1…0` | рабочий стол |
| `Super + Shift + Q` | меню питания |
| `Super + Alt + L` | блокировка |
| `Super + F1` | скриншот всего экрана |
| `Super + Shift + S` | скриншот области |
| `Super + Shift + V` | история буфера (Sway) |
| `Super + Shift + R` | запись экрана (Sway) |
| `Super + Escape` | перечитать конфиг (Sway/SXHKD) |

Полные списки — `Super + /`, `cheatsheet-bspwm`, `sway-cheatsheet`.

## Команды и документация

Все команды лежат в `local/bin` и запускаются по требованию. Список — `rice-help`, справка по имени — `rice-doc <имя>`; описания и детали — в `docs/`.

## Обои

Статичные, без выборщика: `~/.local/share/dotfiles/wallpapers/` — landscape и portrait. Смена — замена файла или правка пути в `bspwmrc` / `sway-display`.

## Известные проблемы

- Picom 12.5 + Dunst: второе и последующие уведомления появляются без анимации.
- Telegram и Firefox: тени контекстных меню отключены в `picom.conf`.
- AMD Ryzen 7000: ноутбук может выключаться вместо сна; помогает `mem_sleep_default=s2idle`.
- Dunst показывает уведомления только на мониторе `0`.
- Celeron N4120: профиль `performance` в PPD недоступен.
- Vim без плагинов; LSP, дерево и автодополнение — в Neovim.
- cliphist может разрезать UTF-8; `clipboard` чинит это через `iconv`.

## Лицензия

MIT — см. [LICENSE](./LICENSE).
