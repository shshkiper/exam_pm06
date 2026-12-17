# Образ приложения: FastAPI и графический клиент
FROM python:3.12-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /opt/notes

# Библиотеки Tkinter и шрифты для кириллицы
RUN apt-get update \
    && apt-get install -y --no-install-recommends fonts-dejavu-core libtk8.6 \
    && rm -rf /var/lib/apt/lists/*

# Зависимости отдельным слоем, чтобы Docker использовал кэш
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

COPY app/myapi.py ./myapi.py
COPY demo.py ./demo.py
COPY assets ./assets

# Приложение работает от обычного пользователя, а не от root
RUN groupadd --gid 10001 notes \
    && useradd --uid 10001 --gid notes --create-home notes \
    && chown -R notes:notes /opt/notes
USER notes

EXPOSE 8000

HEALTHCHECK --interval=20s --timeout=4s --start-period=15s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/docs', timeout=3)"

CMD ["python", "-m", "uvicorn", "myapi:app", "--host", "0.0.0.0", "--port", "8000"]
