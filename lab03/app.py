import logging
import os
import sys

import psycopg
from flask import Flask, jsonify, redirect, request

import storage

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
log.info("сервіс %s ініціалізовано, порт %s", APP_NAME, APP_PORT)


@app.get("/health")
def health():
    # Sadkovyi Yehor. перевіряю, чи база приймає запити.
    with psycopg.connect() as conn:
        conn.execute("SELECT 1")
    return jsonify(status="ok", service=APP_NAME), 200


@app.get("/")
def index():
    return jsonify(
        service=APP_NAME,
        version="1.2.0",
        routes=["/health", "/", "/books", "/covers"],
    ), 200


@app.get("/books")
def list_books():
    with psycopg.connect() as conn:
        rows = conn.execute("SELECT id, title, author FROM books ORDER BY id").fetchall()
    log.info("GET /books -> записів: %d", len(rows))
    return jsonify([{"id": r[0], "title": r[1], "author": r[2]} for r in rows])


@app.post("/books")
def add_book():
    data = request.get_json(silent=True)
    for field in ("title", "author"):
        value = data.get(field) if isinstance(data, dict) else None
        if not isinstance(value, str) or not value.strip():
            log.warning("POST /books -> немає %s", field)
            return jsonify(error=f"поле {field} обов’язкове"), 400

    # Sadkovyi Yehor. передаю назву й автора окремо від тексту SQL.
    with psycopg.connect() as conn:
        conn.execute(
            "INSERT INTO books (title, author) VALUES (%s, %s)",
            (data["title"].strip(), data["author"].strip()),
        )
    log.info("POST /books -> книгу додано")
    return jsonify(created=True), 201


# Sadkovyi Yehor: обкладинки зберігаю в MinIO, а записи книг у PostgreSQL.
@app.post("/covers")
def add_cover():
    f = request.files["file"]
    key = storage.upload(f.stream, f.filename, f.mimetype)
    return jsonify(key=key), 201


@app.get("/covers")
def list_covers():
    return jsonify(storage.list_keys())


@app.get("/covers/<path:key>")
def get_cover(key):
    return redirect(storage.presigned(key, 900), code=302)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=APP_PORT)
