#!/bin/bash
# ==========================================================
# dotfiles-manager.sh — интерактивное меню установки дотфайлов
# ==========================================================
# Запуск: ./dotfiles-manager.sh
# Показывает, что делает каждый пункт, и запускает выбранный
# скрипт. Установщики сами вызывают sudo, меню только передаёт
# управление. Ничего не выполняется без явного выбора.
# ==========================================================

set -u

DOTFILES=$(cd "$(dirname "$0")" && pwd)
cd "$DOTFILES" || exit 1

if [ -t 1 ]; then
    B=$'\033[38;2;122;162;247m'   # blue
    C=$'\033[38;2;125;207;255m'   # cyan
    G=$'\033[38;2;158;206;106m'   # green
    Y=$'\033[38;2;224;175;104m'   # yellow
    D=$'\033[38;2;86;95;137m'     # dim
    R=$'\033[0m'
else
    B= C= G= Y= D= R=
fi

banner() {
    [ -t 1 ] && clear 2>/dev/null
    cat <<EOF
${B}
██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗
██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝
██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗
██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║
██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║
╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝
${R}${C}        Debian 13 · Sway + BSPWM · Tokyo Night${R}
${D}        $DOTFILES${R}
EOF
}

run() {
    printf '\n%s→ %s%s\n' "$C" "$*" "$R"
    "$@"
    local rc=$?
    if [ "$rc" -eq 0 ]; then
        printf '%s✓ готово%s\n' "$G" "$R"
    else
        printf '%s✗ код возврата: %s%s\n' "$Y" "$rc" "$R"
    fi
    return "$rc"
}

pause() {
    printf '\n%sНажми Enter, чтобы вернуться в меню...%s' "$D" "$R"
    read -r _ || exit 0
}

main_menu() {
    banner
    printf '\n%sЧто сделать?%s\n\n' "$Y" "$R"
    printf '  %s1%s) Только дотфайлы      %s— link.sh all: config/ и local/ в $HOME%s\n' "$G" "$R" "$D" "$R"
    printf '  %s2%s) Установить Sway      %s— install.sh --sway: дотфайлы, Wayland, сессия%s\n' "$G" "$R" "$D" "$R"
    printf '  %s3%s) Установить BSPWM     %s— install.sh --bspwm: дотфайлы, X11, сессия%s\n' "$G" "$R" "$D" "$R"
    printf '  %s4%s) Установить общее     %s— install.sh --common: без оконного менеджера%s\n' "$G" "$R" "$D" "$R"
    printf '  %s5%s) Сессии в DM         %s— install-session.sh --both: Sway и BSPWM%s\n' "$G" "$R" "$D" "$R"
    printf '  %s6%s) Дополнительный софт %s— software.sh: медиа, редакторы, архивы%s\n' "$G" "$R" "$D" "$R"
    printf '  %s7%s) Ещё установщики     %s— Yazi, Wine, zram, Cockpit, принтер, npm, LAMP%s\n' "$G" "$R" "$D" "$R"
    printf '  %s8%s) Системные правки    %s— system.sh: тачпад, NetworkManager, сон по крышке%s\n' "$G" "$R" "$D" "$R"
    printf '  %s9%s) Миграция           %s— migrate.sh: старые ссылки на config/ и local/%s\n' "$G" "$R" "$D" "$R"
    printf '  %s10%s) Снять ссылки       %s— unlink.sh: убрать симлинки из $HOME%s\n' "$G" "$R" "$D" "$R"
    printf '  %s0%s) Выход\n' "$G" "$R"
}

extra_menu() {
    banner
    printf '\n%sДополнительные установщики%s\n\n' "$Y" "$R"
    printf '  %s1%s) Yazi         %s— файловый менеджер, превью, поиск%s\n' "$G" "$R" "$D" "$R"
    printf '  %s2%s) Wine         %s— 32/64-бит и winetricks%s\n' "$G" "$R" "$D" "$R"
    printf '  %s3%s) Steam/Proton %s— Steam и драйверы OpenGL/Vulkan%s\n' "$G" "$R" "$D" "$R"
    printf '  %s4%s) zram         %s— сжатый swap под выбранную машину%s\n' "$G" "$R" "$D" "$R"
    printf '  %s5%s) Cockpit      %s— веб-панель управления%s\n' "$G" "$R" "$D" "$R"
    printf '  %s6%s) Принтер      %s— HP LaserJet MFP M28a: печать и сканер%s\n' "$G" "$R" "$D" "$R"
    printf '  %s7%s) npm          %s— Prettier и OpenCode%s\n' "$G" "$R" "$D" "$R"
    printf '  %s8%s) LAMP         %s— Apache, MariaDB, PHP, phpMyAdmin%s\n' "$G" "$R" "$D" "$R"
    printf '  %s9%s) Node.js      %s— NodeSource и npm в ~/.npm-global%s\n' "$G" "$R" "$D" "$R"
    printf '  %s10%s) Laravel     %s— PHP, Composer и Laravel%s\n' "$G" "$R" "$D" "$R"
    printf '  %s0%s) Назад\n' "$G" "$R"
}

confirm() {
    local answer
    printf '%s%s [y/N]%s ' "$Y" "$1" "$R"
    read -r answer || return 1
    case "$answer" in
        y|Y|д|Д) return 0 ;;
        *) return 1 ;;
    esac
}

while :; do
    main_menu
    printf '\n%sВыбор:%s ' "$C" "$R"
    read -r choice || exit 0

    case "$choice" in
        1) run ./scripts/link.sh all ;;
        2) run ./scripts/install.sh --sway ;;
        3) run ./scripts/install.sh --bspwm ;;
        4) run ./scripts/install.sh --common ;;
        5) run ./scripts/install-session.sh --both ;;
        6) run ./scripts/software.sh ;;
        7)
            while :; do
                extra_menu
                printf '\n%sВыбор:%s ' "$C" "$R"
                read -r extra || exit 0
                case "$extra" in
                    1) run ./scripts/install-yazi.sh ;;
                    2) run ./scripts/install-wine.sh ;;
                    3) run ./scripts/install-wine.sh --steam ;;
                    4) run ./scripts/install-zram.sh ;;
                    5) run ./scripts/install-cockpit.sh ;;
                    6) run ./scripts/install-printer.sh ;;
                    7) run ./scripts/install-npm.sh ;;
                    8) run ./scripts/install-lamp.sh ;;
                    9) run ./scripts/install-node.sh ;;
                    10) run ./scripts/install-laravel.sh ;;
                    0|q|Q) break ;;
                    *) printf '%sНет такого пункта%s\n' "$Y" "$R"; sleep 1 ;;
                esac
                pause
            done
            ;;
        8)
            if confirm "Записать системные правки в /etc?"; then
                run sudo ./scripts/system.sh
            fi
            ;;
        9)
            run ./scripts/migrate.sh
            ;;
        10)
            if confirm "Снять симлинки дотфайлов из \$HOME?"; then
                run ./scripts/unlink.sh
            fi
            ;;
        0|q|Q) exit 0 ;;
        *) printf '%sНет такого пункта%s\n' "$Y" "$R"; sleep 1 ;;
    esac
    pause
done
