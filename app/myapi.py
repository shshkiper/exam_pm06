import os
from datetime import datetime

import pymysql
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Notes API", version="1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "127.0.0.1"),
    "port": int(os.getenv("DB_PORT", "3306")),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", ""),
    "database": os.getenv("DB_NAME", "enterprise_db"),
    "charset": "utf8mb4",
    "cursorclass": pymysql.cursors.DictCursor,
}


def get_db_connection():
    try:
        return pymysql.connect(**DB_CONFIG)
    except pymysql.Error as e:
        raise RuntimeError(f"Ошибка подключения к БД: {e}")


@app.get("/notes")
def get_notes():
    conn = None
    try:
        conn = get_db_connection()
        with conn.cursor() as cursor:
            cursor.execute(
                """
                SELECT n.id, n.title, u.login, n.content, n.created_at
                FROM notes n
                LEFT JOIN users u ON n.id_user = u.user_id
                ORDER BY n.id
                """
            )
            rows = cursor.fetchall()

        result = []
        for row in rows:
            login = row["login"] if row["login"] else "unknown"
            created_at = row["created_at"]
            if isinstance(created_at, datetime):
                formatted_date = created_at.strftime("%d.%m.%Y")
            elif created_at:
                try:
                    date_obj = datetime.strptime(str(created_at), "%Y-%m-%d")
                    formatted_date = date_obj.strftime("%d.%m.%Y")
                except ValueError:
                    formatted_date = str(created_at)
            else:
                formatted_date = ""

            result.append(
                {
                    "id": row["id"],
                    "title_user": f"{row['title']} - {login}",
                    "content": row["content"],
                    "formatted_date": formatted_date,
                }
            )
        return result
    except RuntimeError as e:
        raise HTTPException(status_code=500, detail={"error": str(e)})
    except pymysql.Error as e:
        raise HTTPException(status_code=500, detail={"error": f"Ошибка базы данных: {e}"})
    except Exception as e:
        raise HTTPException(status_code=400, detail={"error": f"Некорректный запрос: {e}"})
    finally:
        if conn:
            conn.close()


@app.get("/notes_error")
def get_notes_error():
    bad_config = DB_CONFIG.copy()
    bad_config["database"] = "non_existent_db"
    try:
        conn = pymysql.connect(**bad_config)
        conn.close()
    except pymysql.Error as e:
        raise HTTPException(
            status_code=500,
            detail={"error": f"Ошибка подключения к базе данных: {e}"},
        )
