# ЛР 01. Контейнеризація застосунку засобами Docker

Варіант 2 — каталог книг бібліотеки. Python 3.14, Flask, Gunicorn.
Команди для PowerShell виконуються з теки lab01.

## Локальний запуск

```powershell
py -3.14 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe app.py
```

Зупиніть локальний сервер клавішами Ctrl+C перед запуском контейнера.

## Складання та запуск

```powershell
docker build -t sadkovyi-02-app:1.0.0 .
docker run -d --name books-app -p 8080:8080 -e APP_NAME="Каталог книг" sadkovyi-02-app:1.0.0
```

APP_NAME задає назву сервісу (типово books-service), APP_PORT — внутрішній порт (типово 8080).
Dockerfile.full використовує повний базовий образ для порівняння розмірів.

## Перевірка

```powershell
curl.exe -s http://localhost:8080/health
curl.exe -s http://localhost:8080/
Invoke-RestMethod -Uri http://localhost:8080/books -Method Post -ContentType "application/json; charset=utf-8" -Body '{"title":"Кобзар","author":"Тарас Шевченко"}'
curl.exe -s http://localhost:8080/books
docker logs books-app
```

GET /health перевіряє справність, GET / показує назву, версію й маршрути.
POST /books приймає непорожні рядки title і author та додає id і created (UTC).
GET /books повертає список і кількість книг. Після перезапуску процесу список очищується.

## Зупинка й видалення

```powershell
docker stop books-app
docker rm books-app
```
