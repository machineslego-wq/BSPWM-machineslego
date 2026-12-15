# ==========================================================
# tokyo-night.bash — промпт Bash в палитре Tokyo Night Day
# ==========================================================
# Репозиторий: config/bash/themes → ~/.config/bash/themes
# Подключение: BASH_PROMPT в ~/.bashrc (см. комментарий там).
# Сегменты: Debian → папка → git (ветка + грязно/чисто) → стрелка.
# Внутри git-репозитория — один вызов `git status` на каждый промпт.
# ==========================================================

# Собирается заново перед каждым промптом
prompt_command() {
    local exit_code=$?
    local tty=false
    [ "${TERM:-}" = linux ] && tty=true
    local reset="\[\033[0m\]"

    # --- ПРИГЛУШЕННЫЕ ФОНЫ (Tokyo Night Day) ---
    local bg_muted_cyan="\[\033[48;2;201;207;220m\]"   # #c9cfdc (Фон Дебиана)
    local bg_muted_blue="\[\033[48;2;212;222;242m\]"  # #d4def2 (Фон папки)
    local bg_muted_purp="\[\033[48;2;226;214;245m\]"  # #e2d6f5 (Фон Git)
    local bg_dark="\[\033[48;2;225;226;231m\]"         # #e1e2e7 (Фон терминала)

    # --- ЯРКИЕ ЦВЕТА ТЕКСТА И ИКОНОК ---
    local fg_cyan="\[\033[38;2;0;104;138m\]"      # #00688a (Иконка дебиана)
    local fg_light="\[\033[38;2;55;96;191m\]"     # #3760bf (Светлый текст папки)
    local fg_purple="\[\033[38;2;120;71;189m\]"    # #7847bd (Фиолетовый текст Git)
    local fg_amber="\[\033[38;2;112;86;43m\]"     # #70562b (Изменения в репозитории)
    
    # Стрелка (зеленая при успехе, красная при ошибке)
    local fg_arrow="\[\033[38;2;76;101;47m\]"     # #4c652f
    [ $exit_code -ne 0 ] && fg_arrow="\[\033[38;2;187;41;71m\]" # #bb2947

    # --- ПЕРЕХОДЫ (POWERLINE) ---
    local sep_c_b="\[\033[38;2;201;207;220m\]\[\033[48;2;212;222;242m\]"
    local sep_b_p="\[\033[38;2;212;222;242m\]\[\033[48;2;226;214;245m\]"
    local sep_p_d="\[\033[38;2;226;214;245m\]\[\033[48;2;225;226;231m\]"
    local sep_b_d="\[\033[38;2;212;222;242m\]\[\033[48;2;225;226;231m\]"

    # --- GIT: один вызов; вне репозитория переменные остаются пустыми ---
    local git_branch="" git_oid=""
    local git_dirty=false dirty_mark=""
    local git_out
    if git_out=$(git status --porcelain=v2 --branch -uno 2>/dev/null); then
        local line
        while IFS= read -r line; do
            case $line in
                "# branch.head "*) git_branch="${line#\# branch.head }" ;;
                "# branch.oid "*)  git_oid="${line#\# branch.oid }" ;;
                "#"*) ;;
                *) git_dirty=true ;;
            esac
        done <<< "$git_out"
        [ "$git_branch" = "(detached)" ] && git_branch="${git_oid:0:7}"
        [ "$git_dirty" = true ] && dirty_mark="*"
    fi

    if [ "$tty" = true ]; then
        # ФОЛБЭК ДЛЯ TTY
        PS1="\u@\h:\w"
        [ -n "$git_branch" ] && PS1+=" (git:${git_branch}${dirty_mark})"
        PS1+=" $ "
    else
        # ====================================================
        # ГРАФИЧЕСКИЙ РЕЖИМ
        # ====================================================
        
        # 1. Блок Дебиана
        PS1="${bg_muted_cyan}${fg_cyan}  "
        
        # 2. Блок Папки
        PS1+="${sep_c_b}${bg_muted_blue}${fg_light}  \w "
        
        # 3. Блок Гита: ветка + иконка состояния
        if [ -n "$git_branch" ]; then
            local git_icon="" git_color="${fg_purple}"
            if [ "$git_dirty" = true ]; then
                git_icon=""
                git_color="${fg_amber}"
            fi
            PS1+="${sep_b_p}${bg_muted_purp}${git_color} ${git_icon} ${git_branch} "
            PS1+="${sep_p_d}"
        else
            # Если гита нет, сразу переход на фон терминала
            PS1+="${sep_b_d}"
        fi
        
        # 4. Финальная стрелка
        PS1+="${bg_dark}${fg_arrow}${reset} "
    fi

    # Заголовок окна (только xterm-совместимые терминалы)
    case "${TERM:-}" in
        xterm*|rxvt*)
            PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]${PS1}"
            ;;
    esac
}

PROMPT_COMMAND=prompt_command
prompt_command
