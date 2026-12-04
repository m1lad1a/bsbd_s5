-- Чтение данных
GRANT SELECT ON
    app."Камера",
    app."Видеозапись",
    app."Событие_камеры",
    app."Доступ_к_камере",
    app."Инцидент"
TO app_reader, app_writer, app_owner, auditor;

-- Добавление и изменение данных
GRANT INSERT, UPDATE ON
    app."Камера",
    app."Видеозапись",
    app."Событие_камеры",
    app."Доступ_к_камере",
    app."Инцидент"
TO app_writer, app_owner;

-- Удаление данных
GRANT DELETE ON
    app."Камера",
    app."Видеозапись",
    app."Событие_камеры",
    app."Доступ_к_камере",
    app."Инцидент"
TO app_owner;