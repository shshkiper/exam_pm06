#!/usr/bin/env bash
set -Eeuo pipefail

export PATH="/usr/local/bin:/usr/bin:/bin:${PATH:-}"

if [[ $# -ne 1 ]]; then
    echo "Использование: bash scripts/restore_db.sh backups/dump_enterprise_db_YYYYMMDD_HHMMSS.sql" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
DUMP_FILE="$1"

if [[ "$DUMP_FILE" != /* ]]; then
    DUMP_FILE="$PROJECT_DIR/$DUMP_FILE"
fi

if [[ ! -s "$DUMP_FILE" ]]; then
    echo "Ошибка: файл дампа не найден или пуст: $DUMP_FILE" >&2
    exit 1
fi

cd "$PROJECT_DIR"
docker compose exec -T db sh -c 'exec mysql --user=root --password="$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE"' < "$DUMP_FILE"
echo "База данных восстановлена из файла: $DUMP_FILE"
