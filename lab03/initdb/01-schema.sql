CREATE TABLE IF NOT EXISTS books (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Sadkovyi Yehor: додаю дві книги під час першої ініціалізації бази.
INSERT INTO books (title, author) VALUES
    ('Кобзар', 'Тарас Шевченко'),
    ('Лісова пісня', 'Леся Українка');
