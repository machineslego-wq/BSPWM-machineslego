# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# history length
HISTSIZE=1000
HISTFILESIZE=2000

# check window size
shopt -s checkwinsize

# make less more friendly
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi

# npm: глобальные пакеты без sudo (prefix задан в ~/.npmrc)
if [[ -d "$HOME/.npm-global/bin" && ":$PATH:" != *":$HOME/.npm-global/bin:"* ]]; then
    PATH="$HOME/.npm-global/bin:$PATH"
fi

# Composer: глобальные пакеты (laravel/installer) без sudo
if [[ -d "$HOME/.config/composer/vendor/bin" && ":$PATH:" != *":$HOME/.config/composer/vendor/bin:"* ]]; then
    PATH="$HOME/.config/composer/vendor/bin:$PATH"
fi

export PATH

# Detect TTY vs graphical mode based on TERM
is_tty=false
if [[ "$TERM" == "linux" ]]; then
    is_tty=true
fi

# --- Prompt ---
# Пресеты промпта: ~/.config/bash/themes/<имя>.bash
# Сменить: поправить BASH_PROMPT ниже или запустить `BASH_PROMPT=<имя> bash`.
BASH_PROMPT="${BASH_PROMPT:-tokyo-night-minimal}"
if [ -r "$HOME/.config/bash/themes/$BASH_PROMPT.bash" ]; then
    . "$HOME/.config/bash/themes/$BASH_PROMPT.bash"
else
    PS1='\u@\h:\w\$ '
fi

# ls with eza and icons (только для графического режима)
if [ "$is_tty" = true ]; then
    # ФОЛБЭК ДЛЯ TTY: стоковый ls без иконок
    if [ -x /usr/bin/dircolors ]; then
        test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    fi
    alias ls='ls --color=auto'
    alias ll='ls -la --color=auto'
    alias la='ls -la --color=auto'
    alias l='ls -l --color=auto'
else
    # ГРАФИЧЕСКИЙ РЕЖИМ: eza с иконками
    if [ -x "$(command -v eza)" ]; then
        alias ls='eza --icons --group-directories-first'
        alias ll='eza -la --icons --group-directories-first'
        alias la='eza -la --icons --group-directories-first'
        alias l='eza -l --icons --group-directories-first'
    else
        # Если eza не установлена, тоже используем стоковый ls
        if [ -x /usr/bin/dircolors ]; then
            test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
        fi
        alias ls='ls --color=auto'
        alias ll='ls -la --color=auto'
        alias la='ls -la --color=auto'
        alias l='ls -l --color=auto'
    fi
fi

# --- Fastfetch ---
if [ "$is_tty" = true ]; then
    alias fastfetch='fastfetch --config ~/.config/fastfetch/tty.jsonc'
else
    alias fastfetch='fastfetch --config ~/.config/fastfetch/graphical.jsonc'
fi

# --- Сеть, Bluetooth и питание без лаунчера ---
# Фолбэк, когда rofi/wofi недоступны: те же действия из терминала.
# Под капотом — nmtui / nmcli / bluetoothctl / powerprofilesctl.

# nmtui и другие TUI на libnewt: палитра Tokyo Night
export NEWT_COLORS_FILE="$HOME/.config/newt/colors"
export NMT_NEWT_COLORS_FILE="$HOME/.config/newt/colors"

# Wi-Fi
alias net='nmtui'                                    # Полный TUI: сканирование и пароль
alias wifi-list='nmcli device wifi list'             # Список сетей
alias wifi-on='nmcli radio wifi on'                  # Включить Wi-Fi
alias wifi-off='nmcli radio wifi off'                # Выключить Wi-Fi
wifi-connect() { nmcli device wifi connect "$1"; }           # Сохранённый пароль
wifi-connect-ask() { nmcli device wifi connect "$1" --ask; } # Спросить пароль

# Bluetooth
alias bt='bluetoothctl'                              # Интерактивная оболочка
alias bt-on='bluetoothctl power on'                  # Включить Bluetooth
alias bt-off='bluetoothctl power off'                # Выключить Bluetooth

# Профиль питания
pp() {                                               # Текущий: bal | eco | perf
    case "$(powerprofilesctl get 2>/dev/null)" in
        performance) echo perf ;;
        balanced)    echo bal ;;
        power-saver) echo eco ;;
        *)           powerprofilesctl get ;;
    esac
}
pp-set() {                                           # Профиль: bal | eco | perf
    case "${1:-}" in
        bal|balanced)     powerprofilesctl set balanced ;;
        eco|power-saver)  powerprofilesctl set power-saver ;;
        perf|performance) powerprofilesctl set performance ;;
        *) echo "usage: pp-set {bal|eco|perf}" >&2; return 2 ;;
    esac
}

# Справка: команды репозитория и этот список алиасов
alias rh='rice-help'                                 # То же: rice-help <слово>

# Alias definitions
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# completion
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Cargo
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
