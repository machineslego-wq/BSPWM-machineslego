#!/bin/bash
# ==========================================================
# install-npm.sh — глобальные npm-пакеты
# ==========================================================
# Prettier и OpenCode. Запускать обычным пользователем:
# npm prefix уже настроен на ~/.npm-global (install-node.sh).
# ==========================================================

set -euo pipefail

NPM_PACKAGES=(
    prettier
    @opencode/cli
)

command -v npm >/dev/null 2>&1 || {
    echo "npm не найден. Сначала ./scripts/additional/install-node.sh" >&2
    exit 1
}

echo "=== npm: глобальные пакеты ==="
# opencode ставит бинарник через postinstall — разрешаем только ему.
npm install -g --allow-scripts=@opencode/cli "${NPM_PACKAGES[@]}"
