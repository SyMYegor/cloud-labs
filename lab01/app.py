import logging
import os
import sys
from datetime import datetime, timezone

from flask import Flask, jsonify, request

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    stream=sys.stdout,
)
log = logging.getLogger("app")

APP_PORT = int(os.getenv("APP_PORT", "8080"))
APP_NAME = os.getenv("APP_NAME", "books-service")

app = Flask(__name__)
app.json.ensure_ascii = False

# Sadkovyi Yehor: до ЛР 2 зберігаю книги в пам’яті процесу
BOOKS = []
log.info("сервіс %s ініціалізовано, порт %s", APP_NAME, APP_PORT)


@app.get("/health")
def health():
    return jsonify(status="ok", service=APP_NAME), 200


@app.get("/")
def index():
    return jsonify(
        service=APP_NAME,
        version="1.0.0",
        routes=["/health", "/", "/books"],
    ), 200


@app.get("/books")
def list_books():
    log.info("GET /books -> записів: %d", len(BOOKS))
    return jsonify(items=BOOKS, count=len(BOOKS)), 200


@app.post("/books")
def add_book():
    data = request.get_json(silent=True)
    # Sadkovyi Yehor: для каталогу потрібні назва книги та її автор
    for field in ("title", "author"):
        value = data.get(field) if isinstance(data, dict) else None
        if not isinstance(value, str) or not value.strip():
            log.warning("POST /books -> відхилено: немає %s", field)
            return jsonify(error=f"поле {field} обов’язкове"), 400

    book = {
        "id": len(BOOKS) + 1,
        "title": data["title"].strip(),
        "author": data["author"].strip(),
        "created": datetime.now(timezone.utc).isoformat(),
    }
    BOOKS.append(book)
    log.info("POST /books -> створено id=%s", book["id"])
    return jsonify(book), 201


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=APP_PORT)
