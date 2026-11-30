#!/bin/bash
# ==========================================================
# xinitrc — Запуск графической сессии
# ==========================================================
# Выполняется при старте Xorg (через `startx`).
# Загружает ресурсы X11, задает курсор и запускает BSPWM.
# ==========================================================
# Команды из local/bin (wifi, screenshot, volume и т.д.) — в PATH
export PATH="$HOME/.local/bin:$PATH"
# Передаем переменные X11 в systemd для корректной работы порталов (Flatpak, Thunar и др.) (это фикс)
systemctl --user import-environment DISPLAY XAUTHORITY
# 1. Применяем настройки X11 (шрифты, DPI, цвета из ~/.Xresources)
xrdb -merge "$HOME/.Xresources"

# 2. Настройка курсора мыши
# (тема Bibata-Modern-Ice, размер 24)
export XCURSOR_THEME=Bibata-Modern-Ice
export XCURSOR_SIZE=24
# Qt следует за GTK: платформенная тема gtk3 берёт Adwaita-dark из
# ~/.config/gtk-3.0/settings.ini и color-scheme из gsettings. Своих палитр
# в проекте нет.
export QT_QPA_PLATFORMTHEME=gtk3
# KDE-приложениям (Dolphin) вне Plasma нужен файл меню: KServiceGroup ищет
# $XDG_MENU_PREFIX + applications.menu, в Debian он есть только как
# plasma-applications.menu. Без префикса список «Открыть с помощью» пуст.
export XDG_MENU_PREFIX=plasma-

# Фикс для libreoffice для gtk3
export SAL_USE_VCLPLUGIN=gtk3

# 3. Запуск оконного менеджера
# exec заменяет процесс xinit на BSPWM, чтобы при выходе из WM сессия Xorg
# корректно завершалась.
exec bspwm
