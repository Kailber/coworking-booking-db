-- 1. Проверка версии PostgreSQL
SELECT version();

-- 2. Добавление корректных тестовых данных

INSERT INTO room (code, name, description, capacity, hourly_rate)
VALUES (
    'SMOKE-101',
    'Тестовая переговорная',
    'Помещение для проверки базы данных',
    2,
    500.00
)
ON CONFLICT (code) DO NOTHING;

INSERT INTO app_user (email, full_name, password_hash)
VALUES (
    'smoke@example.com',
    'Smoke Test User',
    'demo-hash-smoke'
)
ON CONFLICT (email) DO NOTHING;

-- 3. Чтение данных

SELECT * FROM room;

SELECT * FROM app_user;

-- 4. Негативные тесты FOREIGN KEY
-- Запускать отдельно: раскомментировать один INSERT.
-- Ожидается ошибка нарушения внешнего ключа.

-- Проверка несуществующего пользователя:
-- INSERT INTO booking (user_id, room_id, starts_at, ends_at)
-- VALUES (999999, 1, '2026-12-06 10:00:00+00',
--         '2026-12-06 12:00:00+00');

-- Проверка несуществующего помещения:
-- INSERT INTO booking (user_id, room_id, starts_at, ends_at)
-- VALUES (1, 999999, '2026-12-06 10:00:00+00',
--         '2026-12-06 12:00:00+00');
