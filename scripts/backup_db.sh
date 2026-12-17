#!/usr/bin/env bash
set -Eeuo pipefail

export PATH="/usr/local/bin:/usr/bin:/bin:${PATH:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="${BACKUP_DIR:-$PROJECT_DIR/backups}"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
INTERVAL_SECONDS="${BACKUP_INTERVAL_SECONDS:-86400}"
DATABASE_NAME="${MYSQL_DATABASE:-enterprise_db}"

make_backup() {
    mkdir -p "$BACKUP_DIR"

    local stamp target temporary
    stamp="$(date '+%Y%m%d_%H%M%S')"
    target="$BACKUP_DIR/dump_${DATABASE_NAME}_${stamp}.sql"
    temporary="${target}.part"

    if [[ "${RUN_IN_CONTAINER:-0}" == "1" ]]; then
        MYSQL_PWD="${MYSQL_ROOT_PASSWORD:?Не задан MYSQL_ROOT_PASSWORD}" mysqldump \
            --host="${BACKUP_DB_HOST:-db}" \
            --port="${BACKUP_DB_PORT:-3306}" \
            --user=root \
            --single-transaction \
            --routines \
            --triggers \
            --events \
            "$DATABASE_NAME" > "$temporary"
    else
        cd "$PROJECT_DIR"
        docker compose exec -T db sh -c 'exec mysqldump --user=root --password="$MYSQL_ROOT_PASSWORD" --single-transaction --routines --triggers --events "$MYSQL_DATABASE"' > "$temporary"
    fi

    if [[ ! -s "$temporary" ]]; then
        rm -f "$temporary"
        echo "Ошибка: дамп базы данных пустой" >&2
        return 1
    fi

    mv "$temporary" "$target"
    find "$BACKUP_DIR" -maxdepth 1 -type f -name 'dump_*.sql' -mtime "+$RETENTION_DAYS" -delete
    echo "Резервная копия создана: $target"
}

if [[ "${1:-}" == "--loop" ]]; then
    while true; do
        make_backup || echo "Не удалось создать резервную копию, следующая попытка по расписанию" >&2
        sleep "$INTERVAL_SECONDS"
    done
else
    make_backup
fi
