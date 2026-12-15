# ==========================================================
# config.fish — Fish shell для BSPWM-machineslego
# ==========================================================

# --- Отключаем приветствие ---
set -g fish_greeting ""

# --- Переменные окружения ---
set -gx EDITOR nvim
set -gx VISUAL nvim
# TERM выставляет сам терминал (alacritty, kitty, foot, wezterm).
# Принудительный xterm-256color может отключить truecolor в TUI.
# set -gx TERM xterm-256color

# --- PATH: добавляем ~/.local/bin (для AppImage и pip --user) ---
if test -d "$HOME/.local/bin"
    fish_add_path --prepend --global "$HOME/.local/bin"
end

# --- Цветной вывод и eza ---
# Проверяем, установлена ли eza. Если да — используем её с иконками,
# если нет — откатываемся на стоковый ls с цветами.
if type -q eza
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --group-directories-first'
    alias la='eza -la --icons --group-directories-first'
    alias l='eza -l --icons --group-directories-first'
    alias lt='eza --tree --level=2 --icons --group-directories-first'
else
    alias ls='ls --color=auto'
    alias ll='ls -la --color=auto'
    alias la='ls -la --color=auto'
end

alias grep='grep --color=auto'

# --- Fastfetch ---
if test "$TERM" = "linux"
    alias fastfetch='fastfetch --config ~/.config/fastfetch/tty.jsonc'
else
    alias fastfetch='fastfetch --config ~/.config/fastfetch/graphical.jsonc'
end

# --- Навигация ---
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# --- Остальные алиасы намеренно убраны ---
# Были: ll/la/lt, df, du, up, in, sr, rm, bspwmreload.
# Полные команды короче и переносимее:
#   sudo apt update && sudo apt upgrade -y
#   sudo apt install <pkg>
#   sudo apt remove  <pkg>
#   bspc wm -r
# `in` был багом (зарезервированное слово fish),
# `rm='sudo apt remove'` — опасный футган.
# При необходимости добавляйте точечно здесь.

# --- Сеть, Bluetooth и питание без лаунчера ---
# Фолбэк, когда rofi/wofi недоступны: те же действия из терминала.
# Под капотом — nmtui / nmcli / bluetoothctl / powerprofilesctl.

# nmtui и другие TUI на libnewt: палитра Tokyo Night
set -gx NEWT_COLORS_FILE "$HOME/.config/newt/colors"
set -gx NMT_NEWT_COLORS_FILE "$HOME/.config/newt/colors"

# Wi-Fi
alias net='nmtui'
alias wifi-list='nmcli device wifi list'
alias wifi-on='nmcli radio wifi on'
alias wifi-off='nmcli radio wifi off'
function wifi-connect
    nmcli device wifi connect $argv[1]
end
function wifi-connect-ask
    nmcli device wifi connect $argv[1] --ask
end

# Bluetooth
alias bt='bluetoothctl'
alias bt-on='bluetoothctl power on'
alias bt-off='bluetoothctl power off'

# Профиль питания
function pp
    switch (powerprofilesctl get 2>/dev/null)
        case performance
            echo perf
        case balanced
            echo bal
        case power-saver
            echo eco
        case '*'
            powerprofilesctl get
    end
end

function pp-set
    switch "$argv[1]"
        case bal balanced
            powerprofilesctl set balanced
        case eco power-saver
            powerprofilesctl set power-saver
        case perf performance
            powerprofilesctl set performance
        case '*'
            echo "usage: pp-set {bal|eco|perf}" >&2
            return 2
    end
end

# Справка: команды репозитория и этот список алиасов
alias rh='rice-help'

# --- Цвета Fish (Tokyo Night Day) ---
set -g fish_color_normal 3760bf
set -g fish_color_command 2b6fd4
set -g fish_color_keyword 7847bd
set -g fish_color_quote 4c652f
set -g fish_color_redirection 00688a
set -g fish_color_end 3760bf
set -g fish_color_error bb2947
set -g fish_color_param 8c6c3e
set -g fish_color_comment 848cb5
set -g fish_color_selection --background=c9cfdc
set -g fish_color_search_match --background=c9cfdc
set -g fish_color_operator 00688a
set -g fish_color_escape 00688a
set -g fish_color_autosuggestion 848cb5

# --- Подсветка в pager / man ---
set -gx PAGER less
set -gx LESS "-R"

# Tide инициализируется автоматически через ~/.config/fish/conf.d/

# --- npm глобальные пакеты без sudo ---
if test -d "$HOME/.npm-global/bin"
    fish_add_path --prepend --global "$HOME/.npm-global/bin"
end

# --- Composer: глобальные пакеты (laravel/installer) без sudo ---
if test -d "$HOME/.config/composer/vendor/bin"
    fish_add_path --prepend --global "$HOME/.config/composer/vendor/bin"
end