# BSPWM-machineslego

[English](./README.md) | **Русский**

Дотфайлы для Debian 13 (Trixie): BSPWM/X11 (основная сессия) и Sway/Wayland в палитре Tokyo Night.

> Это личный сетап, а не универсальный конфиг. Имена мониторов, hostname, пути к обоям и часть пакетов заточены под мои машины. Форкать можно, но адаптация под себя — на форкающем.

## Скриншоты

| BSPWM/X11 | Sway/Wayland |
|---|---|
| ![BSPWM](screenshots/bspwm.webp) | ![Sway](screenshots/sway.webp) |

## Что внутри

- **Сессии:** основа — BSPWM/X11. Sway/Wayland хорош, но костылей слишком много, поэтому он запасной и его стоит вынести в отдельные дотфайлы.
- **Общие дотфайлы:** bash, fish, nvim (AstroNvim), foot, alacritty, yazi, GTK, btop, cava, fastfetch.
- **Команды по требованию:** `local/bin` — `powermenu`, `sway-clipboard`, `zapret`, `sway-*` и другие.
- **Установщики:** `scripts/install-*.sh` для Wine, Yazi, zram, Cockpit, принтера, npm и сессий в дисплей-менеджере.
- **Тема одна:** Tokyo Night для конфигов тайлинга, плюс темы GIMP и CopyQ; GTK/Qt используют системные темы.

## Требования

Debian 13, `git`, `sudo`, интернет для первой установки.

## Установка

```bash
git clone https://github.com/machineslego-wq/BSPWM-machineslego ~/BSPWM-machineslego
cd ~/BSPWM-machineslego
./scripts/install.sh            # всё; или --bspwm, --sway, --common
```

- Без флага — устанавливает всё: пакеты BSPWM + Sway, обе сессии, системные правки.
- `--common` — общие пакеты (шелл, редакторы, приложения, GTK), без оконника.
- `--bspwm` / `--sway` — common + пакеты и сессия одного WM; конфиги линкуются всегда все.
- Интерактивное меню: `./dotfiles-manager.sh` — выбрать действие с одного экрана.
- `install.sh` сначала запускает `link.sh` (все конфиги), затем одной командой ставит пакеты через `sudo apt`.
- Только конфиги: `./scripts/link.sh` — линкует всё из `config/`, `local/` и домашние файлы.
- Сессии Sway/BSPWM: `./scripts/additional/install-session.sh --sway|--bspwm|--both` добавляют пункт в дисплей-менеджер (LightDM, GDM3, SDDM); выбирай пункт `(…-session)`. `startx` использует ту же обёртку.
- Обновление: `git pull && ./scripts/link.sh`.
- Миграция старой раскладки: `./scripts/migrate.sh` (сначала можно `--dry-run`); сохраняет состояние Fish/Tide и локальные данные GIMP/CopyQ.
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
| `Super + Escape` | перечитать конфиг (Sway/SXHKD) |

Полные списки — `Super + /`, `cheatsheet-bspwm`, `sway-cheatsheet`.

## Команды и документация

Все команды лежат в `local/bin` и запускаются по требованию; описания и детали — в `docs/`.

## Обои

Статичные, без выборщика: `~/.local/share/dotfiles/wallpapers/` — landscape и portrait. Смена — замена файла или правка пути в `bspwmrc` / `sway-display`.

## Известные проблемы

- Picom 12.5 + Dunst: второе и последующие уведомления появляются без анимации.
- Telegram и Firefox: тени контекстных меню отключены в `picom.conf`.
- AMD Ryzen 7000: ноутбук может выключаться вместо сна; помогает `mem_sleep_default=s2idle`.
- Dunst показывает уведомления только на мониторе `0`.
- Celeron N4120: профиль `performance` в PPD недоступен.
- Vim без плагинов; LSP, дерево и автодополнение — в Neovim.
- cliphist может разрезать UTF-8; `sway-clipboard` чинит это через `iconv`.

## Лицензия

MIT — см. [LICENSE](./LICENSE).
