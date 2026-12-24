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
    F=$'\033[38;2;192;202;245m'   # foreground
    R=$'\033[0m'
else
    B= C= G= Y= D= F= R=
fi

banner() {
    [ -t 1 ] && clear 2>/dev/null
    cat <<EOF

  ${B}██████╗ ███████╗██████╗ ██╗    ██╗███╗   ███╗
  ██╔══██╗██╔════╝██╔══██╗██║    ██║████╗ ████║
  ██████╔╝███████╗██████╔╝██║ █╗ ██║██╔████╔██║
  ██╔══██╗╚════██║██╔═══╝ ██║███╗██║██║╚██╔╝██║
  ██████╔╝███████║██║     ╚███╔███╔╝██║ ╚═╝ ██║
  ╚═════╝ ╚══════╝╚═╝      ╚══╝╚══╝ ╚═╝     ╚═╝${R}

  ${F}███╗   ███╗ █████╗  ██████╗██╗  ██╗██╗███╗   ██╗███████╗███████╗██╗     ███████╗ ██████╗  ██████╗
  ████╗ ████║██╔══██╗██╔════╝██║  ██║██║████╗  ██║██╔════╝██╔════╝██║     ██╔════╝██╔════╝ ██╔═══██╗
  ██╔████╔██║███████║██║     ███████║██║██╔██╗ ██║█████╗  ███████╗██║     █████╗  ██║  ███╗██║   ██║
  ██║╚██╔╝██║██╔══██║██║     ██╔══██║██║██║╚██╗██║██╔══╝  ╚════██║██║     ██╔══╝  ██║   ██║██║   ██║
  ██║ ╚═╝ ██║██║  ██║╚██████╗██║  ██║██║██║ ╚████║███████╗███████║███████╗███████╗╚██████╔╝╚██████╔╝
  ╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝╚══════╝╚══════╝╚══════╝ ╚═════╝  ╚═════╝${R}

  ${D}$DOTFILES${R}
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

confirm() {
    local answer
    printf '%s%s [y/N]%s ' "$Y" "$1" "$R"
    read -r answer || return 1
    case "$answer" in
        y|Y|д|Д) return 0 ;;
        *) return 1 ;;
    esac
}

main_menu() {
    banner
    printf '\n%sЧто сделать?%s\n\n' "$Y" "$R"
    printf '  %s1%s) Установить всё  %s— BSPWM: конфиги, пакеты, сессия%s\n' "$G" "$R" "$D" "$R"
    printf '  %s2%s) Линковать      %s— только конфиги в $HOME%s\n' "$G" "$R" "$D" "$R"
    printf '  %s3%s) Разлинковать   %s— убрать симлинки из $HOME%s\n' "$G" "$R" "$D" "$R"
    printf '  %s4%s) Допы           %s— установщики и обслуживание%s\n' "$G" "$R" "$D" "$R"
    printf '  %s0%s) Выход\n' "$G" "$R"
}

extra_menu() {
    banner
    printf '\n%sДопы%s\n\n' "$Y" "$R"
    printf '  %s1%s) Доп. софт      %s— медиа, редакторы, архивы%s\n' "$G" "$R" "$D" "$R"
    printf '  %s2%s) Yazi           %s— файловый менеджер, превью, поиск%s\n' "$G" "$R" "$D" "$R"
    printf '  %s3%s) Wine           %s— 32/64-бит и winetricks%s\n' "$G" "$R" "$D" "$R"
    printf '  %s4%s) Steam/Proton   %s— Steam и драйверы OpenGL/Vulkan%s\n' "$G" "$R" "$D" "$R"
    printf '  %s5%s) zram           %s— сжатый swap под выбранную машину%s\n' "$G" "$R" "$D" "$R"
    printf '  %s6%s) Cockpit        %s— веб-панель управления%s\n' "$G" "$R" "$D" "$R"
    printf '  %s7%s) Принтер        %s— HP LaserJet MFP M28a: печать и сканер%s\n' "$G" "$R" "$D" "$R"
    printf '  %s8%s) npm            %s— Prettier и OpenCode%s\n' "$G" "$R" "$D" "$R"
    printf '  %s9%s) LAMP           %s— Apache, MariaDB, PHP, phpMyAdmin%s\n' "$G" "$R" "$D" "$R"
    printf '  %s10%s) Node.js       %s— NodeSource и npm в ~/.npm-global%s\n' "$G" "$R" "$D" "$R"
    printf '  %s11%s) Laravel       %s— PHP, Composer и Laravel%s\n' "$G" "$R" "$D" "$R"
    printf '  %s12%s) Системные правки %s— тачпад, NetworkManager, сон по крышке%s\n' "$G" "$R" "$D" "$R"
    printf '  %s13%s) Миграция      %s— старые ссылки на config/ и local/%s\n' "$G" "$R" "$D" "$R"
    printf '  %s14%s) Сессии в DM   %s— Sway и BSPWM%s\n' "$G" "$R" "$D" "$R"
    printf '  %s0%s) Назад\n' "$G" "$R"
}

extra_loop() {
    while :; do
        extra_menu
        printf '\n%sВыбор:%s ' "$C" "$R"
        read -r extra || return 0
        case "$extra" in
            1) run ./scripts/software.sh ;;
            2) run ./scripts/additional/install-yazi.sh ;;
            3) run ./scripts/additional/install-wine.sh ;;
            4) run ./scripts/additional/install-wine.sh --steam ;;
            5) run ./scripts/additional/install-zram.sh ;;
            6) run ./scripts/additional/install-cockpit.sh ;;
            7) run ./scripts/additional/install-printer.sh ;;
            8) run ./scripts/additional/install-npm.sh ;;
            9) run ./scripts/additional/install-lamp.sh ;;
            10) run ./scripts/additional/install-node.sh ;;
            11) run ./scripts/additional/install-laravel.sh ;;
            12)
                if confirm "Записать системные правки в /etc?"; then
                    run sudo ./scripts/system.sh
                fi
                ;;
            13) run ./scripts/migrate.sh ;;
            14) run ./scripts/additional/install-session.sh --both ;;
            0|q|Q) return 0 ;;
            *) printf '%sНет такого пункта%s\n' "$Y" "$R"; sleep 1 ;;
        esac
        pause
    done
}

while :; do
    main_menu
    printf '\n%sВыбор:%s ' "$C" "$R"
    read -r choice || exit 0

    case "$choice" in
        1) run ./scripts/install.sh --bspwm ;;
        2) run ./scripts/link.sh ;;
        3)
            if confirm "Снять симлинки дотфайлов из \$HOME?"; then
                run ./scripts/unlink.sh
            fi
            ;;
        4) extra_loop ;;
        0|q|Q) exit 0 ;;
        *) printf '%sНет такого пункта%s\n' "$Y" "$R"; sleep 1 ;;
    esac
    pause
done
