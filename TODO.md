# TODO

Короткий блокнот: что осталось, что отвергнуто и какие ограничения приняты.

## В плане

- [ ] Прогнать `scripts/migrate.sh` на всех машинах и удалить его.
- [ ] Проверить `install.sh --common|--bspwm|--sway` на чистой Debian 13.
- [ ] Тонкий клон только common (`git sparse-checkout`) — если понадобится.
- [ ] Держать палитру в 15 компонентах: новые источники цвета не заводить.

## Отвергнуто (не возвращать без просьбы)

- Shell-тема GNOME, темы Firefox, Quickshell.
- Переключатель тем dark/light, прозрачность, авто-темы, тема из обоев.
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
- cliphist режет UTF-8; `wofi-clipboard` чинит через `iconv`.
- Обои — `~/.local/share/dotfiles/wallpapers/`, выборщика нет.
