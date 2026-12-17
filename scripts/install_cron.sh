#!/usr/bin/env bash
set -Eeuo pipefail

# Альтернативный вариант автозапуска через cron хоста.
# Основной вариант уже работает через сервис backup в docker-compose.yml.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
MARKER="# daily-enterprise-backup"
CRON_LINE="15 3 * * * /bin/bash '$PROJECT_DIR/scripts/backup_db.sh' >> '$PROJECT_DIR/backups/cron.log' 2>&1 $MARKER"

mkdir -p "$PROJECT_DIR/backups"

if crontab -l 2>/dev/null | grep -Fq "$MARKER"; then
    echo "Ежедневное резервное копирование уже добавлено в cron."
else
    { crontab -l 2>/dev/null || true; echo "$CRON_LINE"; } | crontab -
    echo "Добавлено задание cron: резервное копирование ежедневно в 03:15."
fi

crontab -l | grep -F "$MARKER"
