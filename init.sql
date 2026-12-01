-- Расширение для поддержки EXCLUDE с числовым идентификатором помещения.
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 1. Пользователи
CREATE TABLE app_user (
    user_id BIGSERIAL PRIMARY KEY,
    email TEXT NOT NULL UNIQUE
        CHECK (position('@' IN email) > 1),
    full_name TEXT NOT NULL,
    phone TEXT,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'client'
        CHECK (role IN ('client', 'admin')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Помещения
CREATE TABLE room (
    room_id BIGSERIAL PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT,
    capacity INTEGER NOT NULL CHECK (capacity > 0),
    hourly_rate NUMERIC(10, 2) NOT NULL
        CHECK (hourly_rate >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 3. Бронирования
CREATE TABLE booking (
    booking_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL
        REFERENCES app_user(user_id) ON DELETE RESTRICT,
    room_id BIGINT NOT NULL
        REFERENCES room(room_id) ON DELETE RESTRICT,
    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL DEFAULT 'confirmed'
        CHECK (status IN ('confirmed', 'cancelled', 'completed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Окончание бронирования должно быть позже начала.
    CONSTRAINT booking_valid_interval
        CHECK (ends_at > starts_at),

    -- Запрещаем пересекающиеся активные бронирования
    -- одного помещения.
    CONSTRAINT booking_no_overlap
        EXCLUDE USING gist (
            room_id WITH =,
            tstzrange(starts_at, ends_at, '[)') WITH &&
        )
        WHERE (status = 'confirmed')
);
