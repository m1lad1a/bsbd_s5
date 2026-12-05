GRANT SELECT ON
    app."Камера",
    app."Видеозапись",
    app."Событие_камеры",
    app."Доступ_к_камере",
    app."Инцидент"
TO app_reader, app_writer, app_owner, auditor;

GRANT INSERT, UPDATE ON
    app."Камера",
    app."Видеозапись",
    app."Событие_камеры",
    app."Доступ_к_камере",
    app."Инцидент"
TO app_writer, app_owner;

GRANT DELETE ON
    app."Камера",
    app."Видеозапись",
    app."Событие_камеры",
    app."Доступ_к_камере",
    app."Инцидент"
TO app_owner;
