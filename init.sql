BEGIN;

-- ЭТАП 0. ПОДГОТОВКА РОЛЕЙ

DO $$
DECLARE r text;
BEGIN
    FOREACH r IN ARRAY ARRAY[
        'app_reader', 'app_writer', 'app_owner', 'auditor',
        'ddl_admin', 'dml_admin', 'security_admin',
        'lab2_function_owner', 'lab4_audit_writer',
        'context_function_owner', 'jit_function_owner',
        'login_log_writer'
    ] LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
            EXECUTE format('CREATE ROLE %I NOLOGIN', r);
        END IF;
    END LOOP;
END $$;


ALTER ROLE app_reader NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE app_writer NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE app_owner NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE auditor NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE ddl_admin NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE dml_admin NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE security_admin NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE lab2_function_owner NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE lab4_audit_writer NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE context_function_owner NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE jit_function_owner NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE login_log_writer NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;

DO $$
DECLARE r text;
BEGIN
    FOREACH r IN ARRAY ARRAY[
        'test_reader', 'test_writer', 'test_auditor',
        'test_ddl', 'test_dml', 'test_owner', 'test_secadmin'
    ] LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
            EXECUTE format('CREATE ROLE %I LOGIN INHERIT', r);
        END IF;
    END LOOP;
END $$;

ALTER ROLE test_reader LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE test_writer LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE test_auditor LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE test_ddl LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE test_dml LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE test_owner LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
ALTER ROLE test_secadmin LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;

GRANT app_reader TO test_reader;
GRANT app_writer TO test_writer;
GRANT auditor TO test_auditor;
GRANT ddl_admin TO test_ddl;
GRANT dml_admin TO test_dml;
GRANT app_owner TO test_owner;
GRANT security_admin TO test_secadmin;

REVOKE app_reader FROM app_writer;

COMMENT ON ROLE app_reader IS 'Роль только для чтения бизнес-данных';
COMMENT ON ROLE app_writer IS 'Роль для изменения бизнес-данных; DELETE видеозаписей контролируется JIT';
COMMENT ON ROLE app_owner IS 'Административная роль управления объектами схемы app';
COMMENT ON ROLE auditor IS 'Роль чтения журналов аудита и просмотра данных всех сегментов';
COMMENT ON ROLE ddl_admin IS 'Администратор DDL';
COMMENT ON ROLE dml_admin IS 'Администратор массового DML';
COMMENT ON ROLE security_admin IS 'Администратор управления ролями и безопасностью';

ALTER ROLE security_admin CREATEROLE;

-- ЭТАП 1. СХЕМЫ, ТАБЛИЦЫ И ИСХОДНЫЕ ИНДЕКСЫ (DDL ЛР1)

CREATE SCHEMA IF NOT EXISTS ref;
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS audit;
CREATE SCHEMA IF NOT EXISTS stg;

COMMENT ON SCHEMA ref IS 'Справочные данные (роли, типы камер, локации)';
COMMENT ON SCHEMA app IS 'Основные бизнес-данные системы видеонаблюдения';
COMMENT ON SCHEMA audit IS 'Журналы аудита и логирование действий';
COMMENT ON SCHEMA stg IS 'Временные таблицы для ETL и обслуживания';

CREATE TABLE ref."Роль_системы"
(
    "ID_роли" integer NOT NULL,
    "Наименование_роли" character varying(50) NOT NULL,
    "Описание" text,
    CONSTRAINT "PK_Роль_системы" PRIMARY KEY ("ID_роли"),
    CONSTRAINT "UQ_Наименование_роли" UNIQUE ("Наименование_роли")
);
COMMENT ON TABLE ref."Роль_системы" IS 'Справочник ролей пользователей';

CREATE TABLE ref."Тип_камеры"
(
    "ID_типа_камеры" integer NOT NULL,
    "Наименование_типа" character varying(50) NOT NULL,
    "Описание" text,
    CONSTRAINT "PK_Тип_камеры" PRIMARY KEY ("ID_типа_камеры"),
    CONSTRAINT "UQ_Наименование_типа" UNIQUE ("Наименование_типа")
);
COMMENT ON TABLE ref."Тип_камеры" IS 'Справочник типов камер видеонаблюдения';

CREATE TABLE ref."Местоположение"
(
    "ID_местоположения" integer NOT NULL,
    "Наименование" character varying(100) NOT NULL,
    "Адрес" character varying(255) NOT NULL,
    "Описание" text,
    CONSTRAINT "PK_Местоположение" PRIMARY KEY ("ID_местоположения")
);
COMMENT ON TABLE ref."Местоположение" IS 'Места установки камер';

CREATE TABLE ref."Уровень_доступа"
(
    "ID_уровня_доступа" integer NOT NULL,
    "Наименование_уровня" character varying(50) NOT NULL,
    "Описание" text,
    CONSTRAINT "PK_Уровень_доступа" PRIMARY KEY ("ID_уровня_доступа"),
    CONSTRAINT "UQ_Наименование_уровня" UNIQUE ("Наименование_уровня")
);
COMMENT ON TABLE ref."Уровень_доступа" IS 'Справочник уровней доступа к камерам';

CREATE TABLE app."Пользователь_системы" 
(
    "ID_пользователя" integer NOT NULL,
    "ID_роли" integer NOT NULL,
    "Имя_пользователя" character varying(50) NOT NULL,
    "Электронная_почта" character varying(254) NOT NULL,
    "Хэш_пароля" text NOT NULL,
    "Активен" boolean NOT NULL DEFAULT true,
    "Дата_создания" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PK_Пользователь_системы" PRIMARY KEY ("ID_пользователя"),
    CONSTRAINT "UQ_Имя_пользователя" UNIQUE ("Имя_пользователя"),
    CONSTRAINT "UQ_Электронная_почта" UNIQUE ("Электронная_почта"),
    CONSTRAINT "FK_Пользователь_Роль" FOREIGN KEY ("ID_роли")
        REFERENCES ref."Роль_системы" ("ID_роли")
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
COMMENT ON TABLE app."Пользователь_системы" IS 'Учетные записи пользователей';

CREATE TABLE app."Камера"
(
    "ID_камеры" integer NOT NULL,
    "ID_типа_камеры" integer NOT NULL,
    "ID_местоположения" integer NOT NULL,
    "Наименование_камеры" character varying(100) NOT NULL,
    "IP-адрес" character varying(45) NOT NULL,
    "Статус" character varying(20) NOT NULL,
    "Дата_установки" date NOT NULL,
    CONSTRAINT "PK_Камера" PRIMARY KEY ("ID_камеры"),
    CONSTRAINT "UQ_IP_адрес" UNIQUE ("IP-адрес"),
    CONSTRAINT "FK_Камера_Тип" FOREIGN KEY ("ID_типа_камеры")
        REFERENCES ref."Тип_камеры" ("ID_типа_камеры")
        ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT "FK_Камера_Местоположение" FOREIGN KEY ("ID_местоположения")
        REFERENCES ref."Местоположение" ("ID_местоположения")
        ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT "CHK_Статус_камеры" CHECK ("Статус" IN ('Работает', 'Не работает', 'Обслуживание'))
);
COMMENT ON TABLE app."Камера" IS 'Камеры видеонаблюдения';

CREATE TABLE app."Видеозапись"
(
    "ID_видеозаписи" integer NOT NULL,
    "ID_камеры" integer NOT NULL,
    "Время_начала" timestamp without time zone NOT NULL,
    "Время_окончания" timestamp without time zone NOT NULL,
    "Путь_к_файлу" text NOT NULL,
    "Размер_файла" integer NOT NULL,
    "Контрольная_сумма" character varying(128) NOT NULL,
    "Статус_хранения" character varying(20) NOT NULL,
    CONSTRAINT "PK_Видеозапись" PRIMARY KEY ("ID_видеозаписи"),
    CONSTRAINT "FK_Видеозапись_Камера" FOREIGN KEY ("ID_камеры")
        REFERENCES app."Камера" ("ID_камеры")
        ON UPDATE NO ACTION ON DELETE CASCADE,
    CONSTRAINT "CHK_Время_записи" CHECK ("Время_окончания" > "Время_начала")
);
COMMENT ON TABLE app."Видеозапись" IS 'Метаданные видеозаписей';

CREATE TABLE app."Событие_камеры"
(
    "ID_события" integer NOT NULL,
    "ID_камеры" integer NOT NULL,
    "Тип_события" character varying(50) NOT NULL,
    "Время_события" timestamp without time zone NOT NULL,
    "Описание" text,
    "Критичность" character varying(20) NOT NULL,
    CONSTRAINT "PK_Событие_камеры" PRIMARY KEY ("ID_события"),
    CONSTRAINT "FK_Событие_Камера" FOREIGN KEY ("ID_камеры")
        REFERENCES app."Камера" ("ID_камеры")
        ON UPDATE NO ACTION ON DELETE CASCADE
);
COMMENT ON TABLE app."Событие_камеры" IS 'События, зафиксированные камерами';

CREATE TABLE app."Доступ_к_камере"
(
    "ID_пользователя" integer NOT NULL,
    "ID_камеры" integer NOT NULL,
    "ID_уровня_доступа" integer NOT NULL,
    "Дата_предоставления" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "Дата_окончания" timestamp without time zone,
    CONSTRAINT "PK_Доступ_к_камере" PRIMARY KEY ("ID_пользователя", "ID_камеры"),
    CONSTRAINT "FK_Доступ_Пользователь" FOREIGN KEY ("ID_пользователя")
        REFERENCES app."Пользователь_системы" ("ID_пользователя")
        ON UPDATE NO ACTION ON DELETE CASCADE,
    CONSTRAINT "FK_Доступ_Камера" FOREIGN KEY ("ID_камеры")
        REFERENCES app."Камера" ("ID_камеры")
        ON UPDATE NO ACTION ON DELETE CASCADE,
    CONSTRAINT "FK_Доступ_Уровень" FOREIGN KEY ("ID_уровня_доступа")
        REFERENCES ref."Уровень_доступа" ("ID_уровня_доступа")
        ON UPDATE NO ACTION ON DELETE NO ACTION
);
COMMENT ON TABLE app."Доступ_к_камере" IS 'Права доступа пользователей к камерам (M:N)';

CREATE TABLE app."Инцидент"
(
    "ID_инцидента" integer NOT NULL,
    "ID_пользователя" integer,
    "ID_камеры" integer,
    "Тип_инцидента" character varying(50) NOT NULL,
    "Описание" text NOT NULL,
    "Критичность" character varying(20) NOT NULL,
    "Время_обнаружения" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "Статус" character varying(20) NOT NULL,
    CONSTRAINT "PK_Инцидент" PRIMARY KEY ("ID_инцидента"),
    CONSTRAINT "FK_Инцидент_Пользователь" FOREIGN KEY ("ID_пользователя")
        REFERENCES app."Пользователь_системы" ("ID_пользователя")
        ON UPDATE NO ACTION ON DELETE SET NULL,
    CONSTRAINT "FK_Инцидент_Камера" FOREIGN KEY ("ID_камеры")
        REFERENCES app."Камера" ("ID_камеры")
        ON UPDATE NO ACTION ON DELETE SET NULL
);
COMMENT ON TABLE app."Инцидент" IS 'Инциденты информационной безопасности';

CREATE TABLE audit."Журнал_записей"
(
    "ID_записи" integer NOT NULL,
    "ID_пользователя" integer NOT NULL,
    "ID_видеозаписи" integer NOT NULL,
    "Действие" character varying(20) NOT NULL,
    "Время_доступа" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "IP_клиента" character varying(45),
    CONSTRAINT "PK_Журнал_записей" PRIMARY KEY ("ID_записи")
);
COMMENT ON TABLE audit."Журнал_записей" IS 'Журнал доступа к видеозаписям';

CREATE TABLE audit."Журнал_подключений"
(
    "ID_подключения" integer NOT NULL,
    "Время_подключения" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "Имя_пользователя" character varying(100) NOT NULL,
    "IP_клиента" character varying(45),
    CONSTRAINT "PK_Журнал_подключений" PRIMARY KEY ("ID_подключения")
);
COMMENT ON TABLE audit."Журнал_подключений" IS 'Журнал подключений к системе';

CREATE TABLE stg."Сырые_данные_камер"
(
    "ID_импорта" integer NOT NULL,
    "Наименование_камеры" character varying(100),
    "IP-адрес" character varying(45),
    "Наименование_локации" character varying(100),
    "Дата_загрузки" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PK_Сырые_данные" PRIMARY KEY ("ID_импорта")
);

CREATE INDEX "IDX_Камера_Локация" ON app."Камера" ("ID_местоположения");
CREATE INDEX "IDX_Видео_Камера_Время" ON app."Видеозапись" ("ID_камеры", "Время_начала");
CREATE INDEX "IDX_Инцидент_Статус" ON app."Инцидент" ("Статус");
CREATE INDEX "IDX_Логин_Время" ON audit."Журнал_подключений" ("Время_подключения");

-- ЭТАП 2. ИСХОДНЫЕ ТЕСТОВЫЕ ДАННЫЕ ЛР1

INSERT INTO ref."Роль_системы" ("ID_роли", "Наименование_роли", "Описание") VALUES
(1, 'Администратор', 'Полный доступ к системе и настройкам'),
(2, 'Оператор', 'Просмотр камер и работа с инцидентами'),
(3, 'Аудитор', 'Только просмотр журналов аудита'),
(4, 'Гость', 'Просмотр общедоступных камер');

INSERT INTO ref."Тип_камеры" ("ID_типа_камеры", "Наименование_типа", "Описание") VALUES
(1, 'PTZ-камера', 'Поворотная камера с зумом'),
(2, 'Фиксированная', 'Стационарная камера наблюдения'),
(3, 'Купольная', 'Вандалозащищенная купольная камера'),
(4, 'IP-камера', 'Сетевая камера высокого разрешения');

INSERT INTO ref."Местоположение" ("ID_местоположения", "Наименование", "Адрес", "Описание") VALUES
(1, 'Проходная №1', 'ул. Ленина, 10', 'Главный вход в здание'),
(2, 'Парковка', 'ул. Ленина, 10 (территория)', 'Парковочная зона для сотрудников'),
(3, 'Серверная', 'ул. Ленина, 10, 3 этаж', 'Помещение с серверами'),
(4, 'Кабинет директора', 'ул. Ленина, 10, 4 этаж', 'Приемная и кабинет'),
(5, 'Склад', 'ул. Ленина, 12', 'Складское помещение');

INSERT INTO ref."Уровень_доступа" ("ID_уровня_доступа", "Наименование_уровня", "Описание") VALUES
(1, 'Полный доступ', 'Просмотр, экспорт и удаление записей'),
(2, 'Просмотр и экспорт', 'Просмотр и скачивание записей'),
(3, 'Только просмотр', 'Просмотр в реальном времени и архиве'),
(4, 'Ограниченный', 'Просмотр только в реальном времени');

INSERT INTO app."Пользователь_системы"
("ID_пользователя", "ID_роли", "Имя_пользователя", "Электронная_почта", "Хэш_пароля", "Активен", "Дата_создания")
VALUES
(1, 1, 'admin', 'admin@security.local', 'sha256$hash1...', true, '2025-01-10 10:00:00'),
(2, 2, 'operator1', 'petrov@security.local', 'sha256$hash2...', true, '2025-02-15 09:30:00'),
(3, 2, 'operator2', 'sidorova@security.local', 'sha256$hash3...', true, '2025-03-20 14:15:00'),
(4, 3, 'auditor', 'smirnov@security.local', 'sha256$hash4...', true, '2025-04-01 11:00:00'),
(5, 4, 'guest', 'guest@security.local', 'sha256$hash5...', false, '2025-05-05 16:45:00'),
(6, 2, 'operator3', 'morozova@security.local', 'sha256$hash6...', true, '2025-06-10 08:00:00'),
(7, 2, 'operator4', 'volkov@security.local', 'sha256$hash7...', true, '2025-07-12 12:30:00'),
(8, 1, 'admin2', 'zaytsev@security.local', 'sha256$hash8...', true, '2025-08-01 10:15:00'),
(9, 4, 'guest2', 'pavlova@security.local', 'sha256$hash9...', true, '2025-09-20 13:45:00'),
(10, 2, 'operator5', 'kozlov@security.local', 'sha256$hash10...', true, '2025-10-01 09:00:00');

INSERT INTO app."Камера"
("ID_камеры", "ID_типа_камеры", "ID_местоположения", "Наименование_камеры", "IP-адрес", "Статус", "Дата_установки")
VALUES
(1, 1, 1, 'CAM-Vhod-PTZ', '192.168.1.10', 'Работает', '2024-01-15'),
(2, 2, 1, 'CAM-Vhod-Fix', '192.168.1.11', 'Работает', '2024-01-15'),
(3, 3, 2, 'CAM-Parking-Dome', '192.168.1.12', 'Работает', '2024-02-20'),
(4, 2, 2, 'CAM-Parking-Fix', '192.168.1.13', 'Обслуживание', '2024-02-20'),
(5, 4, 3, 'CAM-Server-IP', '192.168.1.14', 'Работает', '2024-03-10'),
(6, 1, 4, 'CAM-Director-PTZ', '192.168.1.15', 'Работает', '2024-04-05'),
(7, 3, 5, 'CAM-Sklad-Dome', '192.168.1.16', 'Работает', '2024-05-12'),
(8, 2, 5, 'CAM-Sklad-Fix', '192.168.1.17', 'Не работает', '2024-05-12'),
(9, 4, 3, 'CAM-Server-IP2', '192.168.1.18', 'Работает', '2024-06-01'),
(10, 1, 2, 'CAM-Parking-PTZ', '192.168.1.19', 'Работает', '2024-07-20');

INSERT INTO app."Видеозапись"
("ID_видеозаписи", "ID_камеры", "Время_начала", "Время_окончания", "Путь_к_файлу", "Размер_файла", "Контрольная_сумма", "Статус_хранения")
VALUES
(1, 1, '2025-10-20 08:00:00', '2025-10-20 09:00:00', '/storage/cam1/2025-10-20_08.mp4', 104857600, 'md5:a1b2c3d4...', 'В архиве'),
(2, 2, '2025-10-20 08:00:00', '2025-10-20 09:00:00', '/storage/cam2/2025-10-20_08.mp4', 104857600, 'md5:e5f6g7h8...', 'В архиве'),
(3, 3, '2025-10-20 12:00:00', '2025-10-20 13:00:00', '/storage/cam3/2025-10-20_12.mp4', 209715200, 'md5:i9j0k1l2...', 'В архиве'),
(4, 5, '2025-10-21 10:00:00', '2025-10-21 11:00:00', '/storage/cam5/2025-10-21_10.mp4', 157286400, 'md5:m3n4o5p6...', 'В архиве'),
(5, 6, '2025-10-21 14:00:00', '2025-10-21 15:00:00', '/storage/cam6/2025-10-21_14.mp4', 104857600, 'md5:q7r8s9t0...', 'В архиве'),
(6, 1, '2025-10-22 08:00:00', '2025-10-22 09:00:00', '/storage/cam1/2025-10-22_08.mp4', 104857600, 'md5:u1v2w3x4...', 'Активен'),
(7, 7, '2025-10-22 10:00:00', '2025-10-22 11:00:00', '/storage/cam7/2025-10-22_10.mp4', 314572800, 'md5:y5z6a7b8...', 'Активен'),
(8, 9, '2025-10-22 12:00:00', '2025-10-22 13:00:00', '/storage/cam9/2025-10-22_12.mp4', 209715200, 'md5:c9d0e1f2...', 'Активен'),
(9, 10, '2025-10-22 15:00:00', '2025-10-22 16:00:00', '/storage/cam10/2025-10-22_15.mp4', 104857600, 'md5:g3h4i5j6...', 'Активен'),
(10, 2, '2025-10-23 09:00:00', '2025-10-23 10:00:00', '/storage/cam2/2025-10-23_09.mp4', 104857600, 'md5:k7l8m9n0...', 'Активен'),
(11, 3, '2025-10-23 11:00:00', '2025-10-23 12:00:00', '/storage/cam3/2025-10-23_11.mp4', 209715200, 'md5:o1p2q3r4...', 'Активен'),
(12, 5, '2025-10-23 13:00:00', '2025-10-23 14:00:00', '/storage/cam5/2025-10-23_13.mp4', 157286400, 'md5:s5t6u7v8...', 'Удалено');

INSERT INTO app."Событие_камеры"
("ID_события", "ID_камеры", "Тип_события", "Время_события", "Описание", "Критичность")
VALUES
(1, 1, 'Движение', '2025-10-20 08:10:00', 'Обнаружено движение в зоне проходной', 'Low'),
(2, 2, 'Движение', '2025-10-20 08:12:00', 'Проход сотрудника по пропуску', 'Low'),
(3, 3, 'Звук', '2025-10-20 12:25:00', 'Резкий звук (сигнал автомобиля)', 'Medium'),
(4, 5, 'Движение', '2025-10-21 10:05:00', 'Движение в серверной', 'High'),
(5, 6, 'Движение', '2025-10-21 14:20:00', 'Посетитель в приемной', 'Low'),
(6, 7, 'Движение', '2025-10-22 10:40:00', 'Движение на складе в нерабочее время', 'Critical'),
(7, 9, 'Тревога', '2025-10-22 12:15:00', 'Срабатывание датчика дыма', 'Critical'),
(8, 10, 'Движение', '2025-10-22 15:25:00', 'Оставленный предмет на парковке', 'High'),
(9, 1, 'Сбой', '2025-10-23 09:05:00', 'Кратковременная потеря видеосигнала', 'Medium'),
(10, 2, 'Движение', '2025-10-23 09:15:00', 'Массовое скопление людей', 'High');

INSERT INTO app."Доступ_к_камере"
("ID_пользователя", "ID_камеры", "ID_уровня_доступа", "Дата_предоставления", "Дата_окончания")
VALUES
(1, 1, 1, '2025-01-10 10:00:00', NULL),
(1, 2, 1, '2025-01-10 10:00:00', NULL),
(2, 1, 2, '2025-02-15 09:30:00', '2025-12-31 23:59:59'),
(2, 2, 2, '2025-02-15 09:30:00', '2025-12-31 23:59:59'),
(2, 3, 3, '2025-02-15 09:30:00', NULL),
(3, 3, 2, '2025-03-20 14:15:00', NULL),
(4, 1, 3, '2025-04-01 11:00:00', NULL),
(5, 1, 4, '2025-05-05 16:45:00', '2025-06-05 16:45:00'),
(6, 5, 2, '2025-06-10 08:00:00', NULL),
(7, 7, 2, '2025-07-12 12:30:00', NULL),
(8, 1, 1, '2025-08-01 10:15:00', NULL),
(9, 2, 3, '2025-09-20 13:45:00', NULL);

INSERT INTO app."Инцидент"
("ID_инцидента", "ID_пользователя", "ID_камеры", "Тип_инцидента", "Описание", "Критичность", "Время_обнаружения", "Статус")
VALUES
(1, 2, 1, 'Несанкционированный доступ', 'Попытка прохода без пропуска', 'High', '2025-10-20 08:15:00', 'Закрыт'),
(2, 3, 3, 'ДТП', 'Столкновение на парковке', 'Medium', '2025-10-20 12:30:00', 'В работе'),
(3, 6, 5, 'Сбой оборудования', 'Камера потеряла связь', 'Low', '2025-10-21 10:05:00', 'Закрыт'),
(4, 7, 7, 'Кража', 'Попытка выноса товара со склада', 'Critical', '2025-10-22 10:45:00', 'В работе'),
(5, 10, 10, 'Подозрительный предмет', 'Оставленная сумка на парковке', 'High', '2025-10-22 15:20:00', 'Открыт'),
(6, 2, 2, 'Драка', 'Конфликт на проходной', 'High', '2025-10-23 09:10:00', 'Закрыт'),
(7, 3, 3, 'Пожарная тревога', 'Срабатывание датчика дыма', 'Critical', '2025-10-23 11:30:00', 'В работе'),
(8, 6, 5, 'Несанкционированный доступ', 'Попытка входа в серверную', 'High', '2025-10-23 13:05:00', 'Открыт'),
(9, 1, 1, 'Системный сбой', 'Ошибка записи на диск', 'Medium', '2025-10-24 08:00:00', 'В работе'),
(10, 10, 10, 'Нарушение правил', 'Курение в неположенном месте', 'Low', '2025-10-24 09:30:00', 'Закрыт');

INSERT INTO audit."Журнал_записей"
("ID_записи", "ID_пользователя", "ID_видеозаписи", "Действие", "Время_доступа", "IP_клиента")
VALUES
(1, 1, 1, 'Просмотр', '2025-10-20 10:00:00', '192.168.1.100'),
(2, 2, 1, 'Экспорт', '2025-10-20 10:15:00', '192.168.1.101'),
(3, 2, 2, 'Просмотр', '2025-10-20 10:30:00', '192.168.1.101'),
(4, 3, 3, 'Экспорт', '2025-10-20 13:00:00', '192.168.1.102'),
(5, 1, 4, 'Удаление', '2025-10-21 11:30:00', '192.168.1.100'),
(6, 7, 7, 'Просмотр', '2025-10-22 10:50:00', '192.168.1.103'),
(7, 10, 10, 'Просмотр', '2025-10-22 15:30:00', '192.168.1.104'),
(8, 2, 6, 'Просмотр', '2025-10-22 08:30:00', '192.168.1.101'),
(9, 6, 8, 'Экспорт', '2025-10-22 13:15:00', '192.168.1.105'),
(10, 3, 9, 'Просмотр', '2025-10-22 16:20:00', '192.168.1.102');

INSERT INTO audit."Журнал_подключений"
("ID_подключения", "Время_подключения", "Имя_пользователя", "IP_клиента")
VALUES
(1, '2025-10-20 07:55:00', 'admin', '192.168.1.100'),
(2, '2025-10-20 08:05:00', 'operator1', '192.168.1.101'),
(3, '2025-10-20 12:50:00', 'operator2', '192.168.1.102'),
(4, '2025-10-21 09:55:00', 'admin', '192.168.1.100'),
(5, '2025-10-21 10:00:00', 'operator3', '192.168.1.105'),
(6, '2025-10-22 07:45:00', 'operator1', '192.168.1.101'),
(7, '2025-10-22 10:40:00', 'operator4', '192.168.1.103'),
(8, '2025-10-22 15:15:00', 'operator5', '192.168.1.104'),
(9, '2025-10-23 08:55:00', 'operator2', '192.168.1.102'),
(10, '2025-10-23 11:20:00', 'operator3', '192.168.1.105');

INSERT INTO stg."Сырые_данные_камер"
("ID_импорта", "Наименование_камеры", "IP-адрес", "Наименование_локации", "Дата_загрузки")
VALUES
(1, 'CAM-New-Entry', '192.168.1.20', 'Проходная №2', CURRENT_TIMESTAMP),
(2, 'CAM-New-Exit', '192.168.1.21', 'Проходная №2', CURRENT_TIMESTAMP),
(3, 'CAM-Street-1', '192.168.1.22', 'Улица Ленина', CURRENT_TIMESTAMP),
(4, 'CAM-Street-2', '192.168.1.23', 'Улица Ленина', CURRENT_TIMESTAMP),
(5, 'CAM-Backyard', '192.168.1.24', 'Задний двор', CURRENT_TIMESTAMP),
(6, 'CAM-Gate', '192.168.1.25', 'Ворота', CURRENT_TIMESTAMP),
(7, 'CAM-Garage', '192.168.1.26', 'Гараж', CURRENT_TIMESTAMP),
(8, 'CAM-Hall', '192.168.1.27', 'Холл 1 этажа', CURRENT_TIMESTAMP),
(9, 'CAM-Cafe', '192.168.1.28', 'Столовая', CURRENT_TIMESTAMP),
(10, 'CAM-Lobby', '192.168.1.29', 'Лобби', CURRENT_TIMESTAMP);

-- ЭТАП 3. СЕГМЕНТАЦИЯ ДАННЫХ (ЛР3)

CREATE TABLE ref."Сегмент" (
    "ID_сегмента" integer NOT NULL,
    "Наименование" varchar(100) NOT NULL,
    "ID_местоположения" integer NOT NULL,
    CONSTRAINT "PK_Сегмент" PRIMARY KEY ("ID_сегмента"),
    CONSTRAINT "UQ_Сегмент_Местоположение" UNIQUE ("ID_местоположения"),
    CONSTRAINT "FK_Сегмент_Местоположение"
        FOREIGN KEY ("ID_местоположения")
        REFERENCES ref."Местоположение" ("ID_местоположения")
);

INSERT INTO ref."Сегмент" ("ID_сегмента", "Наименование", "ID_местоположения")
SELECT "ID_местоположения", "Наименование", "ID_местоположения"
FROM ref."Местоположение"
ORDER BY "ID_местоположения";

ALTER TABLE app."Камера" ADD COLUMN segment_id integer;
ALTER TABLE app."Видеозапись" ADD COLUMN segment_id integer;
ALTER TABLE app."Событие_камеры" ADD COLUMN segment_id integer;
ALTER TABLE app."Доступ_к_камере" ADD COLUMN segment_id integer;
ALTER TABLE app."Инцидент" ADD COLUMN segment_id integer;

UPDATE app."Камера" c
SET segment_id = s."ID_сегмента"
FROM ref."Сегмент" s
WHERE s."ID_местоположения" = c."ID_местоположения";

UPDATE app."Видеозапись" v
SET segment_id = c.segment_id
FROM app."Камера" c
WHERE c."ID_камеры" = v."ID_камеры";

UPDATE app."Событие_камеры" e
SET segment_id = c.segment_id
FROM app."Камера" c
WHERE c."ID_камеры" = e."ID_камеры";

UPDATE app."Доступ_к_камере" a
SET segment_id = c.segment_id
FROM app."Камера" c
WHERE c."ID_камеры" = a."ID_камеры";

UPDATE app."Инцидент" i
SET segment_id = c.segment_id
FROM app."Камера" c
WHERE c."ID_камеры" = i."ID_камеры";

ALTER TABLE app."Камера" ALTER COLUMN segment_id SET NOT NULL;
ALTER TABLE app."Видеозапись" ALTER COLUMN segment_id SET NOT NULL;
ALTER TABLE app."Событие_камеры" ALTER COLUMN segment_id SET NOT NULL;
ALTER TABLE app."Доступ_к_камере" ALTER COLUMN segment_id SET NOT NULL;
ALTER TABLE app."Инцидент" ALTER COLUMN segment_id SET NOT NULL;

ALTER TABLE app."Камера"
    ADD CONSTRAINT "FK_Камера_Сегмент" FOREIGN KEY (segment_id)
    REFERENCES ref."Сегмент" ("ID_сегмента");
ALTER TABLE app."Видеозапись"
    ADD CONSTRAINT "FK_Видеозапись_Сегмент" FOREIGN KEY (segment_id)
    REFERENCES ref."Сегмент" ("ID_сегмента");
ALTER TABLE app."Событие_камеры"
    ADD CONSTRAINT "FK_Событие_Сегмент" FOREIGN KEY (segment_id)
    REFERENCES ref."Сегмент" ("ID_сегмента");
ALTER TABLE app."Доступ_к_камере"
    ADD CONSTRAINT "FK_Доступ_Сегмент" FOREIGN KEY (segment_id)
    REFERENCES ref."Сегмент" ("ID_сегмента");
ALTER TABLE app."Инцидент"
    ADD CONSTRAINT "FK_Инцидент_Сегмент" FOREIGN KEY (segment_id)
    REFERENCES ref."Сегмент" ("ID_сегмента");

CREATE INDEX idx_camera_segment ON app."Камера" (segment_id, "ID_камеры");
CREATE INDEX idx_video_segment ON app."Видеозапись" (segment_id, "ID_камеры");
CREATE INDEX idx_event_segment ON app."Событие_камеры" (segment_id, "ID_камеры");
CREATE INDEX idx_access_segment ON app."Доступ_к_камере" (segment_id, "ID_камеры");
CREATE INDEX idx_incident_segment_status
    ON app."Инцидент" (segment_id, "Статус");

CREATE TABLE app."Пользователь_сегмент" (
    "ID_пользователя" integer NOT NULL,
    segment_id integer NOT NULL,
    CONSTRAINT "PK_Пользователь_сегмент"
        PRIMARY KEY ("ID_пользователя", segment_id),
    CONSTRAINT "FK_Пользователь_сегмент_Пользователь"
        FOREIGN KEY ("ID_пользователя")
        REFERENCES app."Пользователь_системы" ("ID_пользователя"),
    CONSTRAINT "FK_Пользователь_сегмент_Сегмент"
        FOREIGN KEY (segment_id)
        REFERENCES ref."Сегмент" ("ID_сегмента")
);

INSERT INTO app."Пользователь_сегмент" ("ID_пользователя", segment_id)
SELECT DISTINCT a."ID_пользователя", c.segment_id
FROM app."Доступ_к_камере" a
JOIN app."Камера" c ON c."ID_камеры" = a."ID_камеры";

CREATE TABLE app."Роль_сегмент" (
    role_name name NOT NULL,
    segment_id integer NOT NULL,
    CONSTRAINT "PK_Роль_сегмент" PRIMARY KEY (role_name, segment_id),
    CONSTRAINT "FK_Роль_сегмент_Сегмент"
        FOREIGN KEY (segment_id)
        REFERENCES ref."Сегмент" ("ID_сегмента")
);

INSERT INTO app."Роль_сегмент" (role_name, segment_id) VALUES
    ('app_reader', 1), ('test_reader', 1),
    ('app_writer', 2), ('test_writer', 2);

INSERT INTO app."Роль_сегмент" (role_name, segment_id)
SELECT r.role_name, s.segment_id
FROM (VALUES
    ('app_owner'::name), ('test_owner'::name),
    ('auditor'::name), ('test_auditor'::name),
    ('dml_admin'::name), ('test_dml'::name),
    ('lab2_function_owner'::name)
) AS r(role_name)
CROSS JOIN generate_series(1, 5) AS s(segment_id);

-- ЭТАП 4. ПРИВИЛЕГИИ, DEFAULT PRIVILEGES И ОГРАНИЧЕНИЕ PUBLIC

REVOKE ALL ON SCHEMA ref, app, audit, stg FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA ref, app, audit, stg FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA ref, app, audit, stg FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA ref, app, audit, stg FROM PUBLIC;

GRANT USAGE ON SCHEMA ref, app TO app_reader, app_writer, app_owner;
GRANT USAGE ON SCHEMA app, audit, ref TO auditor;
GRANT USAGE ON SCHEMA audit TO app_reader, app_writer, app_owner, ddl_admin, dml_admin, security_admin;
GRANT USAGE ON SCHEMA app, ref TO dml_admin;
GRANT USAGE ON SCHEMA app, ref, audit TO lab2_function_owner;
GRANT USAGE ON SCHEMA app, ref TO context_function_owner;
GRANT USAGE ON SCHEMA audit TO lab4_audit_writer, jit_function_owner, login_log_writer;
GRANT USAGE ON SCHEMA app TO jit_function_owner;
GRANT USAGE, CREATE ON SCHEMA app TO app_owner;
GRANT USAGE, CREATE ON SCHEMA app, ref TO ddl_admin;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA app TO app_owner;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA app TO app_owner;

GRANT SELECT ON ALL TABLES IN SCHEMA ref TO app_reader, app_writer, app_owner;
GRANT SELECT ON
    app."Камера", app."Событие_камеры", app."Доступ_к_камере", app."Инцидент"
TO app_reader, app_writer, app_owner, auditor;

GRANT SELECT (
    "ID_видеозаписи", "ID_камеры", "Время_начала", "Время_окончания",
    "Размер_файла", "Статус_хранения", segment_id
) ON app."Видеозапись" TO app_reader, app_writer, auditor;
GRANT SELECT ON app."Видеозапись" TO app_owner;

GRANT INSERT, UPDATE ON
    app."Камера", app."Событие_камеры", app."Доступ_к_камере", app."Инцидент"
TO app_writer;
GRANT INSERT ON app."Видеозапись" TO app_writer;
GRANT UPDATE ("Статус_хранения") ON app."Видеозапись" TO app_writer;

GRANT DELETE ON
    app."Камера", app."Событие_камеры", app."Доступ_к_камере", app."Инцидент"
TO app_owner;
GRANT DELETE ON app."Видеозапись" TO app_owner;

GRANT SELECT ON app."Роль_сегмент", app."Пользователь_сегмент"
TO app_reader, app_writer, app_owner, auditor, dml_admin, lab2_function_owner;
GRANT SELECT ON ref."Сегмент"
TO app_reader, app_writer, app_owner, auditor, context_function_owner;

GRANT SELECT ON audit."Журнал_записей", audit."Журнал_подключений"
TO auditor;
GRANT SELECT ON audit.function_calls TO auditor;

GRANT INSERT, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA app, ref TO dml_admin;
REVOKE TRUNCATE ON ALL TABLES IN SCHEMA app, ref FROM dml_admin;

REVOKE INSERT, DELETE, TRUNCATE ON
    app."Пользователь_системы",
    app."Роль_сегмент",
    app."Пользователь_сегмент",
    ref."Сегмент",
    ref."Роль_системы"
FROM dml_admin;
ALTER ROLE security_admin CREATEROLE;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA app
    GRANT SELECT ON TABLES TO app_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA app
    GRANT INSERT, UPDATE ON TABLES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA app
    GRANT USAGE, SELECT ON SEQUENCES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA ref
    GRANT SELECT ON TABLES TO app_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
    GRANT SELECT ON TABLES TO app_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
    GRANT INSERT, UPDATE ON TABLES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
    GRANT USAGE, SELECT ON SEQUENCES TO app_writer;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA ref
    GRANT SELECT ON TABLES TO app_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres
    REVOKE ALL ON TABLES FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres
    REVOKE ALL ON SEQUENCES FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres
    REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner
    REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- ЭТАП 5. ВКЛЮЧЕНИЕ RLS И ПОЛИТИКИ (ЛР3)

ALTER TABLE app."Камера" ENABLE ROW LEVEL SECURITY;
ALTER TABLE app."Видеозапись" ENABLE ROW LEVEL SECURITY;
ALTER TABLE app."Событие_камеры" ENABLE ROW LEVEL SECURITY;
ALTER TABLE app."Доступ_к_камере" ENABLE ROW LEVEL SECURITY;
ALTER TABLE app."Инцидент" ENABLE ROW LEVEL SECURITY;

ALTER TABLE app."Камера" FORCE ROW LEVEL SECURITY;
ALTER TABLE app."Видеозапись" FORCE ROW LEVEL SECURITY;
ALTER TABLE app."Событие_камеры" FORCE ROW LEVEL SECURITY;
ALTER TABLE app."Доступ_к_камере" FORCE ROW LEVEL SECURITY;
ALTER TABLE app."Инцидент" FORCE ROW LEVEL SECURITY;

CREATE POLICY camera_select_policy
ON app."Камера"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1
            FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Камера".segment_id
            )
        )
    )
);

CREATE POLICY video_select_policy
ON app."Видеозапись"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Видеозапись".segment_id
            )
        )
    )
);

CREATE POLICY event_select_policy
ON app."Событие_камеры"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Событие_камеры".segment_id
            )
        )
    )
);

CREATE POLICY access_select_policy
ON app."Доступ_к_камере"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Доступ_к_камере".segment_id
            )
        )
    )
);

CREATE POLICY incident_select_policy
ON app."Инцидент"
FOR SELECT
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Инцидент".segment_id
            )
        )
    )
);

CREATE POLICY camera_insert_policy
ON app."Камера"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Камера".segment_id
            )
        )
    )
);

CREATE POLICY video_insert_policy
ON app."Видеозапись"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Видеозапись".segment_id
            )
        )
    )
);

CREATE POLICY event_insert_policy
ON app."Событие_камеры"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Событие_камеры".segment_id
            )
        )
    )
);

CREATE POLICY access_insert_policy
ON app."Доступ_к_камере"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Доступ_к_камере".segment_id
            )
        )
    )
);

CREATE POLICY incident_insert_policy
ON app."Инцидент"
FOR INSERT
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Инцидент".segment_id
            )
        )
    )
);

CREATE POLICY camera_update_policy
ON app."Камера"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Камера".segment_id
            )
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Камера".segment_id
            )
        )
    )
);

CREATE POLICY video_update_policy
ON app."Видеозапись"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Видеозапись".segment_id
            )
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Видеозапись".segment_id
            )
        )
    )
);

CREATE POLICY event_update_policy
ON app."Событие_камеры"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Событие_камеры".segment_id
            )
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Событие_камеры".segment_id
            )
        )
    )
);

CREATE POLICY access_update_policy
ON app."Доступ_к_камере"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Доступ_к_камере".segment_id
            )
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Доступ_к_камере".segment_id
            )
        )
    )
);

CREATE POLICY incident_update_policy
ON app."Инцидент"
FOR UPDATE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Инцидент".segment_id
            )
        )
    )
)
WITH CHECK (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Инцидент".segment_id
            )
        )
    )
);

CREATE POLICY camera_delete_policy
ON app."Камера"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Камера".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Камера".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Камера".segment_id
            )
        )
    )
);

CREATE POLICY video_delete_policy
ON app."Видеозапись"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Видеозапись".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Видеозапись".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Видеозапись".segment_id
            )
        )
    )
);

CREATE POLICY event_delete_policy
ON app."Событие_камеры"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Событие_камеры".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Событие_камеры".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Событие_камеры".segment_id
            )
        )
    )
);

CREATE POLICY access_delete_policy
ON app."Доступ_к_камере"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Доступ_к_камере".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Доступ_к_камере".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Доступ_к_камере".segment_id
            )
        )
    )
);

CREATE POLICY incident_delete_policy
ON app."Инцидент"
FOR DELETE
USING (
    (
        (
            NULLIF(current_setting('app.segment_id', true), '') IS NULL
            OR app."Инцидент".segment_id = NULLIF(
                current_setting('app.segment_id', true), ''
            )::integer
        )
        AND EXISTS (
            SELECT 1 FROM app."Роль_сегмент" rs
            WHERE rs.role_name = current_user
              AND rs.segment_id = app."Инцидент".segment_id
        )
        AND (
            NULLIF(current_setting('app.actor_id', true), '') IS NULL
            OR EXISTS (
                SELECT 1
                FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = app."Инцидент".segment_id
            )
        )
    )
);


CREATE POLICY camera_auditor_policy
ON app."Камера"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY video_auditor_policy
ON app."Видеозапись"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY event_auditor_policy
ON app."Событие_камеры"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY access_auditor_policy
ON app."Доступ_к_камере"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

CREATE POLICY incident_auditor_policy
ON app."Инцидент"
AS PERMISSIVE
FOR SELECT
TO auditor
USING (
    current_user = 'auditor'
    OR segment_id = NULLIF(
        current_setting('app.segment_id', true), ''
    )::integer
);

GRANT SELECT ON app."Пользователь_системы", app."Роль_сегмент",
    app."Пользователь_сегмент" TO context_function_owner;
GRANT SELECT ON ref."Сегмент" TO context_function_owner;
GRANT CREATE ON SCHEMA app TO context_function_owner;

CREATE OR REPLACE FUNCTION app.set_session_ctx(
    p_segment_id integer,
    p_actor_id integer
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_role name;
    v_is_auditor boolean;
BEGIN
    v_role := COALESCE(
        NULLIF(current_setting('role', true), 'none'),
        session_user::text
    )::name;

    IF NOT EXISTS (
        SELECT 1 FROM app."Пользователь_системы"
        WHERE "ID_пользователя" = p_actor_id AND "Активен" = true
    ) THEN
        RAISE EXCEPTION 'Пользователь не найден или заблокирован';
    END IF;

    v_is_auditor := pg_has_role(v_role, 'auditor', 'member');

    IF NOT v_is_auditor THEN
        IF NOT EXISTS (
            SELECT 1 FROM app."Роль_сегмент"
            WHERE role_name = v_role AND segment_id = p_segment_id
        ) THEN
            RAISE EXCEPTION 'Роли % запрещён доступ к сегменту %', v_role, p_segment_id;
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент"
            WHERE "ID_пользователя" = p_actor_id AND segment_id = p_segment_id
        ) THEN
            RAISE EXCEPTION 'Пользователь не имеет доступа к указанному сегменту';
        END IF;
    ELSE
        IF NOT EXISTS (
            SELECT 1 FROM ref."Сегмент" WHERE "ID_сегмента" = p_segment_id
        ) THEN
            RAISE EXCEPTION 'Указанный сегмент не существует';
        END IF;
    END IF;

    PERFORM set_config('app.segment_id', p_segment_id::text, true);
    PERFORM set_config('app.actor_id', p_actor_id::text, true);
END;
$$;

ALTER FUNCTION app.set_session_ctx(integer, integer) OWNER TO context_function_owner;
REVOKE CREATE ON SCHEMA app FROM context_function_owner;
REVOKE ALL ON FUNCTION app.set_session_ctx(integer, integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION app.set_session_ctx(integer, integer)
    TO app_reader, app_writer, app_owner, auditor;

-- ЭТАП 6. SECURITY DEFINER-ФУНКЦИИ И ЖУРНАЛ ИХ ВЫЗОВОВ (ЛР2)

CREATE TABLE audit.function_calls (
    call_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    call_time timestamptz NOT NULL DEFAULT clock_timestamp(),
    function_name text NOT NULL,
    caller_role name NOT NULL,
    input_params jsonb NOT NULL,
    success boolean NOT NULL,
    message text
);
REVOKE ALL ON audit.function_calls FROM PUBLIC, app_reader, app_writer, app_owner;
GRANT INSERT ON audit.function_calls TO lab2_function_owner;
GRANT USAGE, SELECT ON SEQUENCE audit.function_calls_call_id_seq TO lab2_function_owner;
GRANT SELECT ON audit.function_calls TO auditor;

GRANT SELECT ON app."Камера", app."Видеозапись", app."Пользователь_системы",
    app."Доступ_к_камере", app."Роль_сегмент", app."Пользователь_сегмент"
TO lab2_function_owner;
GRANT SELECT ON ref."Уровень_доступа", ref."Сегмент" TO lab2_function_owner;
GRANT INSERT, UPDATE ON app."Камера" TO lab2_function_owner;
GRANT INSERT, UPDATE ON app."Видеозапись", app."Доступ_к_камере" TO lab2_function_owner;
GRANT CREATE ON SCHEMA app TO lab2_function_owner;

CREATE SEQUENCE app.video_record_id_seq;
SELECT setval(
    'app.video_record_id_seq',
    GREATEST(COALESCE((SELECT MAX("ID_видеозаписи") FROM app."Видеозапись"), 0), 1),
    COALESCE((SELECT MAX("ID_видеозаписи") FROM app."Видеозапись"), 0) > 0
);
ALTER TABLE app."Видеозапись"
    ALTER COLUMN "ID_видеозаписи" SET DEFAULT nextval('app.video_record_id_seq');
ALTER SEQUENCE app.video_record_id_seq OWNED BY app."Видеозапись"."ID_видеозаписи";
GRANT USAGE, SELECT ON SEQUENCE app.video_record_id_seq TO app_writer, lab2_function_owner;
GRANT ALL PRIVILEGES ON SEQUENCE app.video_record_id_seq TO app_owner;

CREATE OR REPLACE FUNCTION app.register_video_record(
    p_camera_id integer,
    p_start timestamp,
    p_end timestamp,
    p_file_path text,
    p_file_size integer,
    p_checksum varchar,
    p_storage_status varchar DEFAULT 'Активен'
)
RETURNS TABLE(success boolean, video_id integer, message text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_id integer;
    v_segment_id integer;
    v_success boolean := false;
    v_message text;
    v_caller name;
BEGIN
    v_caller := COALESCE(NULLIF(current_setting('role', true), 'none'), session_user::text)::name;
    video_id := NULL;
    BEGIN
        IF p_camera_id IS NULL OR p_camera_id <= 0 THEN
            RAISE EXCEPTION 'Некорректный идентификатор камеры';
        END IF;
        IF p_start IS NULL OR p_end IS NULL OR p_end <= p_start THEN
            RAISE EXCEPTION 'Время окончания должно быть позже времени начала';
        END IF;
        IF p_file_path IS NULL OR p_file_path !~ '^/storage/[A-Za-z0-9_./-]+$'
           OR p_file_path ~ '(^|/)\.\.(/|$)' THEN
            RAISE EXCEPTION 'Недопустимый путь к видеофайлу';
        END IF;
        IF p_file_size IS NULL OR p_file_size <= 0 THEN
            RAISE EXCEPTION 'Размер видеофайла должен быть положительным';
        END IF;
        IF p_checksum IS NULL OR length(btrim(p_checksum)) < 16 THEN
            RAISE EXCEPTION 'Контрольная сумма отсутствует или слишком короткая';
        END IF;
        IF p_storage_status IS NULL OR p_storage_status NOT IN ('Активен', 'В архиве') THEN
            RAISE EXCEPTION 'Недопустимый статус хранения видеозаписи';
        END IF;

        SELECT c.segment_id INTO v_segment_id
        FROM app."Камера" c
        WHERE c."ID_камеры" = p_camera_id AND c."Статус" = 'Работает';
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Камера не найдена или не находится в рабочем состоянии';
        END IF;
        IF NULLIF(current_setting('app.segment_id', true), '')::integer
            IS DISTINCT FROM v_segment_id THEN
            RAISE EXCEPTION 'Камера не относится к текущему сегменту';
        END IF;
        IF NULLIF(current_setting('app.actor_id', true), '') IS NULL
           OR NOT EXISTS (
                SELECT 1 FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = v_segment_id
           ) THEN
            RAISE EXCEPTION 'Пользователь не имеет доступа к сегменту камеры';
        END IF;

        INSERT INTO app."Видеозапись" (
            "ID_камеры", "Время_начала", "Время_окончания", "Путь_к_файлу",
            "Размер_файла", "Контрольная_сумма", "Статус_хранения", segment_id
        ) VALUES (
            p_camera_id, p_start, p_end, p_file_path,
            p_file_size, p_checksum, p_storage_status, v_segment_id
        ) RETURNING "ID_видеозаписи" INTO v_id;

        v_success := true;
        v_message := 'Метаданные видеозаписи успешно зарегистрированы';
    EXCEPTION WHEN OTHERS THEN
        v_message := SQLERRM;
    END;

    INSERT INTO audit.function_calls(function_name, caller_role, input_params, success, message)
    VALUES (
        'app.register_video_record', v_caller,
        jsonb_build_object('camera_id', p_camera_id, 'start', p_start, 'end', p_end,
            'file_size', p_file_size, 'storage_status', p_storage_status),
        v_success, v_message
    );
    success := v_success;
    video_id := v_id;
    message := v_message;
    RETURN NEXT;
END;
$$;

CREATE OR REPLACE FUNCTION app.change_camera_status(
    p_camera_id integer,
    p_new_status varchar
)
RETURNS TABLE(success boolean, message text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_old_status varchar(20);
    v_segment_id integer;
    v_success boolean := false;
    v_message text;
    v_caller name;
BEGIN
    v_caller := COALESCE(NULLIF(current_setting('role', true), 'none'), session_user::text)::name;
    BEGIN
        IF p_camera_id IS NULL OR p_camera_id <= 0 THEN
            RAISE EXCEPTION 'Некорректный идентификатор камеры';
        END IF;
        IF p_new_status IS NULL OR p_new_status NOT IN ('Работает', 'Не работает', 'Обслуживание') THEN
            RAISE EXCEPTION 'Недопустимый статус камеры';
        END IF;
        SELECT c."Статус", c.segment_id
        INTO v_old_status, v_segment_id
        FROM app."Камера" c
        WHERE c."ID_камеры" = p_camera_id
        FOR UPDATE;
        IF NOT FOUND THEN RAISE EXCEPTION 'Камера не найдена'; END IF;
        IF NULLIF(current_setting('app.segment_id', true), '')::integer
            IS DISTINCT FROM v_segment_id THEN
            RAISE EXCEPTION 'Камера не относится к текущему сегменту';
        END IF;
        IF NULLIF(current_setting('app.actor_id', true), '') IS NULL
           OR NOT EXISTS (
                SELECT 1 FROM app."Пользователь_сегмент" us
                WHERE us."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND us.segment_id = v_segment_id
           ) THEN
            RAISE EXCEPTION 'Пользователь не имеет доступа к сегменту камеры';
        END IF;
        IF v_old_status = p_new_status THEN RAISE EXCEPTION 'Камера уже имеет указанный статус'; END IF;
        UPDATE app."Камера" SET "Статус" = p_new_status WHERE "ID_камеры" = p_camera_id;
        v_success := true;
        v_message := 'Статус камеры успешно изменён';
    EXCEPTION WHEN OTHERS THEN
        v_message := SQLERRM;
    END;
    INSERT INTO audit.function_calls(function_name, caller_role, input_params, success, message)
    VALUES ('app.change_camera_status', v_caller,
        jsonb_build_object('camera_id', p_camera_id, 'new_status', p_new_status),
        v_success, v_message);
    success := v_success;
    message := v_message;
    RETURN NEXT;
END;
$$;

CREATE OR REPLACE FUNCTION app.grant_camera_access(
    p_user_id integer,
    p_camera_id integer,
    p_access_level_id integer,
    p_end_date timestamp DEFAULT NULL
)
RETURNS TABLE(success boolean, message text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_segment_id integer;
    v_success boolean := false;
    v_message text;
    v_caller name;
BEGIN
    v_caller := COALESCE(NULLIF(current_setting('role', true), 'none'), session_user::text)::name;
    BEGIN
        IF p_user_id IS NULL OR p_user_id <= 0 OR p_camera_id IS NULL OR p_camera_id <= 0
           OR p_access_level_id IS NULL OR p_access_level_id <= 0 THEN
            RAISE EXCEPTION 'Идентификаторы пользователя, камеры и уровня доступа должны быть положительными';
        END IF;
        IF p_end_date IS NOT NULL AND p_end_date <= CURRENT_TIMESTAMP THEN
            RAISE EXCEPTION 'Дата окончания доступа должна быть в будущем';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM app."Пользователь_системы"
            WHERE "ID_пользователя" = p_user_id AND "Активен" = true
        ) THEN RAISE EXCEPTION 'Пользователь не найден или заблокирован'; END IF;
        SELECT c.segment_id INTO v_segment_id
        FROM app."Камера" c WHERE c."ID_камеры" = p_camera_id;
        IF NOT FOUND THEN RAISE EXCEPTION 'Камера не найдена или недоступна в текущем сегменте'; END IF;
        IF NULLIF(current_setting('app.segment_id', true), '')::integer IS DISTINCT FROM v_segment_id THEN
            RAISE EXCEPTION 'Камера не относится к текущему сегменту';
        END IF;
        IF NULLIF(current_setting('app.actor_id', true), '') IS NULL
           OR NOT EXISTS (
                SELECT 1 FROM app."Пользователь_сегмент" caller_seg
                WHERE caller_seg."ID_пользователя" =
                    NULLIF(current_setting('app.actor_id', true), '')::integer
                  AND caller_seg.segment_id = v_segment_id
           ) THEN
            RAISE EXCEPTION 'Вызывающий пользователь не имеет доступа к сегменту камеры';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM app."Пользователь_сегмент" us
            WHERE us."ID_пользователя" = p_user_id AND us.segment_id = v_segment_id
        ) THEN RAISE EXCEPTION 'Пользователь не назначен в сегмент камеры'; END IF;
        IF NOT EXISTS (
            SELECT 1 FROM ref."Уровень_доступа"
            WHERE "ID_уровня_доступа" = p_access_level_id
        ) THEN RAISE EXCEPTION 'Уровень доступа не найден'; END IF;

        INSERT INTO app."Доступ_к_камере"(
            "ID_пользователя", "ID_камеры", "ID_уровня_доступа",
            "Дата_предоставления", "Дата_окончания", segment_id
        ) VALUES (
            p_user_id, p_camera_id, p_access_level_id,
            CURRENT_TIMESTAMP, p_end_date, v_segment_id
        )
        ON CONFLICT ("ID_пользователя", "ID_камеры")
        DO UPDATE SET
            "ID_уровня_доступа" = EXCLUDED."ID_уровня_доступа",
            "Дата_предоставления" = CURRENT_TIMESTAMP,
            "Дата_окончания" = EXCLUDED."Дата_окончания",
            segment_id = EXCLUDED.segment_id
        WHERE app."Доступ_к_камере"."Дата_окончания" IS NOT NULL
          AND app."Доступ_к_камере"."Дата_окончания" < CURRENT_TIMESTAMP;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Для пользователя уже существует действующее назначение доступа к этой камере';
        END IF;
        v_success := true;
        v_message := 'Доступ к камере успешно предоставлен или обновлён';
    EXCEPTION WHEN OTHERS THEN
        v_message := SQLERRM;
    END;
    INSERT INTO audit.function_calls(function_name, caller_role, input_params, success, message)
    VALUES ('app.grant_camera_access', v_caller,
        jsonb_build_object('user_id', p_user_id, 'camera_id', p_camera_id,
            'access_level_id', p_access_level_id, 'end_date', p_end_date),
        v_success, v_message);
    success := v_success;
    message := v_message;
    RETURN NEXT;
END;
$$;

ALTER FUNCTION app.register_video_record(integer,timestamp,timestamp,text,integer,varchar,varchar)
    OWNER TO lab2_function_owner;
ALTER FUNCTION app.change_camera_status(integer,varchar) OWNER TO lab2_function_owner;
ALTER FUNCTION app.grant_camera_access(integer,integer,integer,timestamp) OWNER TO lab2_function_owner;
REVOKE CREATE ON SCHEMA app FROM lab2_function_owner;
REVOKE ALL ON FUNCTION app.register_video_record(integer,timestamp,timestamp,text,integer,varchar,varchar) FROM PUBLIC;
REVOKE ALL ON FUNCTION app.change_camera_status(integer,varchar) FROM PUBLIC;
REVOKE ALL ON FUNCTION app.grant_camera_access(integer,integer,integer,timestamp) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION app.register_video_record(integer,timestamp,timestamp,text,integer,varchar,varchar) TO app_writer;
GRANT EXECUTE ON FUNCTION app.change_camera_status(integer,varchar) TO app_writer;
GRANT EXECUTE ON FUNCTION app.grant_camera_access(integer,integer,integer,timestamp) TO app_writer;

-- ЭТАП 7. БЕЗОПАСНЫЕ ПРЕДСТАВЛЕНИЯ (ЛР4)

CREATE OR REPLACE VIEW app.v_video_record_work
WITH (security_barrier = true, security_invoker = true)
AS
SELECT
    "ID_видеозаписи", "ID_камеры", "Время_начала", "Время_окончания",
    "Размер_файла", "Статус_хранения", segment_id
FROM app."Видеозапись"
WHERE "Статус_хранения" = 'Активен'
WITH CASCADED CHECK OPTION;

GRANT SELECT ON app.v_video_record_work TO app_reader, app_writer, app_owner;
GRANT UPDATE ("Статус_хранения") ON app.v_video_record_work TO app_writer;
GRANT UPDATE ON app.v_video_record_work TO app_owner;

CREATE OR REPLACE VIEW app.v_camera_statistics
WITH (security_barrier = true, security_invoker = true)
AS
SELECT
    c.segment_id,
    COUNT(DISTINCT c."ID_камеры") AS camera_count,
    COUNT(DISTINCT v."ID_видеозаписи") AS video_count,
    COALESCE(SUM(v."Размер_файла"), 0) AS total_video_size
FROM app."Камера" c
LEFT JOIN app."Видеозапись" v
    ON c."ID_камеры" = v."ID_камеры"
   AND c.segment_id = v.segment_id
GROUP BY c.segment_id;
GRANT SELECT ON app.v_camera_statistics TO app_reader, app_writer, app_owner, auditor;

-- ЭТАП 8. АУДИТ ИЗМЕНЕНИЙ (ЛР4)

GRANT CREATE ON SCHEMA audit TO lab4_audit_writer;

CREATE TABLE audit.row_change_log (
    log_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    login_role name NOT NULL,
    session_role name NOT NULL,
    schema_name name NOT NULL,
    table_name name NOT NULL,
    operation text NOT NULL CHECK (operation IN ('UPDATE', 'DELETE')),
    row_id bigint NOT NULL,
    segment_id integer NOT NULL,
    old_data jsonb NOT NULL,
    new_data jsonb,
    changed_fields text[] NOT NULL,
    CHECK (
        (operation = 'DELETE' AND new_data IS NULL)
        OR (operation = 'UPDATE' AND new_data IS NOT NULL)
    )
);
ALTER TABLE audit.row_change_log OWNER TO lab4_audit_writer;
ALTER SEQUENCE audit.row_change_log_log_id_seq OWNER TO lab4_audit_writer;
GRANT INSERT, SELECT, DELETE ON audit.row_change_log TO lab4_audit_writer;
GRANT USAGE, SELECT ON SEQUENCE audit.row_change_log_log_id_seq TO lab4_audit_writer;
GRANT SELECT ON audit.row_change_log TO auditor;
REVOKE ALL ON audit.row_change_log FROM PUBLIC, app_reader, app_writer, app_owner;

CREATE OR REPLACE FUNCTION audit.log_row_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $function$
DECLARE
    id_key text;
    safe_keys text[];
    old_row jsonb;
    new_row jsonb;
    old_snapshot jsonb;
    new_snapshot jsonb;
    changed text[] := ARRAY[]::text[];
BEGIN
    IF TG_TABLE_SCHEMA <> 'app' OR TG_OP NOT IN ('UPDATE', 'DELETE') THEN
        RAISE EXCEPTION 'Unexpected audit trigger context';
    END IF;

    CASE TG_TABLE_NAME
        WHEN 'Камера' THEN
            id_key := 'ID_камеры';
            safe_keys := ARRAY['ID_камеры','ID_типа_камеры','ID_местоположения',
                'Наименование_камеры','IP-адрес','Статус','Дата_установки','segment_id'];
        WHEN 'Видеозапись' THEN
            id_key := 'ID_видеозаписи';
            safe_keys := ARRAY['ID_видеозаписи','ID_камеры','Время_начала',
                'Время_окончания','Размер_файла','Статус_хранения','segment_id'];
        WHEN 'Инцидент' THEN
            id_key := 'ID_инцидента';
            safe_keys := ARRAY['ID_инцидента','ID_пользователя','ID_камеры',
                'Тип_инцидента','Критичность','Время_обнаружения','Статус','segment_id'];
        ELSE
            RAISE EXCEPTION 'Unexpected audited table: %', TG_TABLE_NAME;
    END CASE;

    old_row := to_jsonb(OLD);
    SELECT COALESCE(jsonb_object_agg(e.key,
        CASE WHEN e.key = 'IP-адрес' AND e.value <> 'null'::jsonb
             THEN to_jsonb(CASE
                 WHEN (e.value #>> '{}') ~ '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'
                 THEN split_part(e.value #>> '{}', '.', 1) || '.***.***.***'
                 ELSE '***' END)
             ELSE e.value END), '{}'::jsonb)
    INTO old_snapshot
    FROM jsonb_each(old_row) AS e
    WHERE e.key = ANY(safe_keys);

    IF TG_OP = 'UPDATE' THEN
        new_row := to_jsonb(NEW);
        SELECT COALESCE(jsonb_object_agg(e.key,
            CASE WHEN e.key = 'IP-адрес' AND e.value <> 'null'::jsonb
                 THEN to_jsonb(CASE
                     WHEN (e.value #>> '{}') ~ '^[0-9]{1,3}(\.[0-9]{1,3}){3}$'
                     THEN split_part(e.value #>> '{}', '.', 1) || '.***.***.***'
                     ELSE '***' END)
                 ELSE e.value END), '{}'::jsonb)
        INTO new_snapshot
        FROM jsonb_each(new_row) AS e
        WHERE e.key = ANY(safe_keys);

        SELECT COALESCE(array_agg(k.key ORDER BY k.key), ARRAY[]::text[])
        INTO changed
        FROM unnest(safe_keys) AS k(key)
        WHERE old_row -> k.key IS DISTINCT FROM new_row -> k.key;
    END IF;

    INSERT INTO audit.row_change_log (
        login_role, session_role, schema_name, table_name, operation,
        row_id, segment_id, old_data, new_data, changed_fields
    ) VALUES (
        session_user,
        COALESCE(NULLIF(current_setting('role', true), 'none'), session_user::text)::name,
        TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP,
        (old_row ->> id_key)::bigint,
        (old_row ->> 'segment_id')::integer,
        old_snapshot, new_snapshot, changed
    );
    RETURN NULL;
END;
$function$;
ALTER FUNCTION audit.log_row_change() OWNER TO lab4_audit_writer;
REVOKE ALL ON FUNCTION audit.log_row_change() FROM PUBLIC;

CREATE TRIGGER trg_lab4_camera_history
AFTER UPDATE OR DELETE ON app."Камера"
FOR EACH ROW EXECUTE FUNCTION audit.log_row_change();
CREATE TRIGGER trg_lab4_video_history
AFTER UPDATE OR DELETE ON app."Видеозапись"
FOR EACH ROW EXECUTE FUNCTION audit.log_row_change();
CREATE TRIGGER trg_lab4_incident_history
AFTER UPDATE OR DELETE ON app."Инцидент"
FOR EACH ROW EXECUTE FUNCTION audit.log_row_change();

CREATE TABLE audit.row_change_log_archive (
    log_id bigint PRIMARY KEY,
    changed_at timestamptz NOT NULL,
    login_role name NOT NULL,
    session_role name NOT NULL,
    schema_name name NOT NULL,
    table_name name NOT NULL,
    operation text NOT NULL CHECK (operation IN ('UPDATE', 'DELETE')),
    row_id bigint NOT NULL,
    segment_id integer NOT NULL,
    old_data jsonb NOT NULL,
    new_data jsonb,
    changed_fields text[] NOT NULL,
    archived_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (
        (operation = 'DELETE' AND new_data IS NULL)
        OR (operation = 'UPDATE' AND new_data IS NOT NULL)
    )
);
ALTER TABLE audit.row_change_log_archive OWNER TO lab4_audit_writer;
REVOKE ALL ON audit.row_change_log_archive FROM PUBLIC;
GRANT SELECT ON audit.row_change_log_archive TO auditor;

CREATE OR REPLACE FUNCTION audit.backup_audit_logs(days_interval integer)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $function$
DECLARE
    moved bigint;
BEGIN
    IF days_interval IS NULL OR days_interval < 1 THEN
        RAISE EXCEPTION 'Срок хранения должен быть положительным числом дней'
            USING ERRCODE = '22023';
    END IF;

    WITH removed AS (
        DELETE FROM audit.row_change_log
        WHERE changed_at < statement_timestamp() - make_interval(days => days_interval)
        RETURNING log_id, changed_at, login_role, session_role, schema_name,
            table_name, operation, row_id, segment_id, old_data, new_data, changed_fields
    )
    INSERT INTO audit.row_change_log_archive (
        log_id, changed_at, login_role, session_role, schema_name, table_name,
        operation, row_id, segment_id, old_data, new_data, changed_fields
    )
    SELECT log_id, changed_at, login_role, session_role, schema_name, table_name,
        operation, row_id, segment_id, old_data, new_data, changed_fields
    FROM removed;

    GET DIAGNOSTICS moved = ROW_COUNT;
    RETURN moved;
END;
$function$;
ALTER FUNCTION audit.backup_audit_logs(integer) OWNER TO lab4_audit_writer;
REVOKE CREATE ON SCHEMA audit FROM lab4_audit_writer;
REVOKE ALL ON FUNCTION audit.backup_audit_logs(integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION audit.backup_audit_logs(integer) TO app_owner;
GRANT USAGE ON SCHEMA audit TO app_owner;

-- ЭТАП 9. ЖУРНАЛИРОВАНИЕ ПОДКЛЮЧЕНИЙ

GRANT USAGE ON SCHEMA audit TO login_log_writer;
GRANT CREATE ON SCHEMA audit TO login_log_writer;

CREATE SEQUENCE audit.login_connection_id_seq;
SELECT setval(
    'audit.login_connection_id_seq',
    GREATEST(COALESCE((SELECT MAX("ID_подключения")
                       FROM audit."Журнал_подключений"), 0), 1),
    COALESCE((SELECT MAX("ID_подключения")
              FROM audit."Журнал_подключений"), 0) > 0
);
ALTER TABLE audit."Журнал_подключений"
    ALTER COLUMN "ID_подключения"
    SET DEFAULT nextval('audit.login_connection_id_seq');
GRANT USAGE, SELECT ON SEQUENCE audit.login_connection_id_seq TO login_log_writer;
GRANT INSERT ON audit."Журнал_подключений" TO login_log_writer;

CREATE OR REPLACE FUNCTION audit.fn_log_login()
RETURNS event_trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF NOT pg_is_in_recovery() THEN
        INSERT INTO audit."Журнал_подключений" (
            "Время_подключения", "Имя_пользователя", "IP_клиента"
        ) VALUES (
            clock_timestamp(), session_user, inet_client_addr()::text
        );
    END IF;
END;
$$;
ALTER FUNCTION audit.fn_log_login() OWNER TO login_log_writer;
REVOKE CREATE ON SCHEMA audit FROM login_log_writer;
REVOKE ALL ON FUNCTION audit.fn_log_login() FROM PUBLIC;

CREATE EVENT TRIGGER trg_log_login
ON login
EXECUTE FUNCTION audit.fn_log_login();

-- ЭТАП 10. JUST-IN-TIME ACCESS

GRANT CREATE ON SCHEMA app, audit TO jit_function_owner;

CREATE TABLE audit.temp_access_grants (
    grant_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    backend_pid integer NOT NULL,
    caller_role name NOT NULL,
    operation text NOT NULL,
    access_token uuid NOT NULL,
    request_time timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL
);
ALTER TABLE audit.temp_access_grants OWNER TO jit_function_owner;
REVOKE ALL ON audit.temp_access_grants FROM PUBLIC;

CREATE TABLE audit.temp_access_log (
    log_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    request_time timestamptz NOT NULL DEFAULT clock_timestamp(),
    caller_role name NOT NULL,
    operation text NOT NULL,
    expires_at timestamptz NOT NULL,
    backend_pid integer NOT NULL
);
ALTER TABLE audit.temp_access_log OWNER TO jit_function_owner;
REVOKE ALL ON audit.temp_access_log FROM PUBLIC;
GRANT SELECT ON audit.temp_access_log TO auditor;

CREATE OR REPLACE FUNCTION app.request_temp_privilege(
    operation_name text,
    duration_min integer
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_role name;
    v_token uuid;
    v_expires_at timestamptz;
BEGIN
    v_role := COALESCE(
        NULLIF(current_setting('role', true), 'none'),
        session_user::text
    )::name;

    IF v_role <> 'app_writer'
       OR NOT pg_has_role(session_user, 'app_writer', 'MEMBER') THEN
        RAISE EXCEPTION 'Запрос временного доступа запрещён для роли %', v_role
            USING ERRCODE = '42501';
    END IF;
    IF operation_name IS DISTINCT FROM 'DELETE_VIDEO' THEN
        RAISE EXCEPTION 'Недопустимая операция: %', operation_name;
    END IF;
    IF duration_min IS NULL OR duration_min < 1 OR duration_min > 60 THEN
        RAISE EXCEPTION 'Продолжительность должна составлять от 1 до 60 минут';
    END IF;

    v_token := gen_random_uuid();
    v_expires_at := clock_timestamp() + make_interval(mins => duration_min);

    INSERT INTO audit.temp_access_grants(
        backend_pid, caller_role, operation, access_token, expires_at
    ) VALUES (
        pg_backend_pid(), v_role, operation_name, v_token, v_expires_at
    );

    INSERT INTO audit.temp_access_log(
        caller_role, operation, expires_at, backend_pid
    ) VALUES (
        v_role, operation_name, v_expires_at, pg_backend_pid()
    );

    PERFORM set_config('app.temp_privilege_token', v_token::text, false);
    RETURN 'Временный доступ предоставлен до ' || v_expires_at;
END;
$$;
ALTER FUNCTION app.request_temp_privilege(text, integer) OWNER TO jit_function_owner;

CREATE OR REPLACE FUNCTION audit.check_temp_privilege()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_role name;
    v_token uuid;
    v_allowed boolean;
BEGIN
    v_role := COALESCE(
        NULLIF(current_setting('role', true), 'none'),
        session_user::text
    )::name;

    IF v_role = 'postgres' OR v_role = 'app_owner'
       OR session_user = 'postgres'
       OR pg_has_role(session_user, 'app_owner', 'MEMBER') THEN
        RETURN OLD;
    END IF;

    IF v_role <> 'app_writer' THEN
        RAISE EXCEPTION 'Удаление запрещено: операция доступна только app_writer'
            USING ERRCODE = '42501';
    END IF;

    BEGIN
        v_token := NULLIF(current_setting('app.temp_privilege_token', true), '')::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
        v_token := NULL;
    END;

    SELECT EXISTS (
        SELECT 1 FROM audit.temp_access_grants g
        WHERE g.backend_pid = pg_backend_pid()
          AND g.caller_role = v_role
          AND g.operation = 'DELETE_VIDEO'
          AND g.access_token = v_token
          AND g.expires_at > clock_timestamp()
    ) INTO v_allowed;

    IF NOT v_allowed THEN
        RAISE EXCEPTION 'Удаление запрещено: временное разрешение отсутствует или истекло'
            USING ERRCODE = '42501';
    END IF;
    RETURN OLD;
END;
$$;
ALTER FUNCTION audit.check_temp_privilege() OWNER TO jit_function_owner;
REVOKE CREATE ON SCHEMA app, audit FROM jit_function_owner;
REVOKE ALL ON FUNCTION app.request_temp_privilege(text, integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION audit.check_temp_privilege() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION app.request_temp_privilege(text, integer) TO app_writer;

CREATE TRIGGER trg_video_jit_before_delete
BEFORE DELETE ON app."Видеозапись"
FOR EACH ROW EXECUTE FUNCTION audit.check_temp_privilege();
GRANT DELETE ON app."Видеозапись" TO app_writer;

-- ЭТАП 11. ТЕСТОВЫЕ ОБЪЕКТЫ ДЛЯ СРАВНЕНИЯ CHECK И BEFORE-ТРИГГЕРА (ЛР2)

CREATE TABLE stg.video_check_benchmark (
    id bigint PRIMARY KEY,
    start_time timestamp NOT NULL,
    end_time timestamp NOT NULL,
    file_size integer NOT NULL,
    CONSTRAINT ck_video_check_benchmark
        CHECK (end_time > start_time AND file_size > 0)
);

CREATE TABLE stg.video_trigger_benchmark (
    id bigint PRIMARY KEY,
    start_time timestamp NOT NULL,
    end_time timestamp NOT NULL,
    file_size integer NOT NULL
);

CREATE OR REPLACE FUNCTION stg.fn_validate_video_benchmark()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.end_time <= NEW.start_time OR NEW.file_size <= 0 THEN
        RAISE EXCEPTION 'Некорректные метаданные видеозаписи'
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_video_benchmark_validation
BEFORE INSERT OR UPDATE ON stg.video_trigger_benchmark
FOR EACH ROW EXECUTE FUNCTION stg.fn_validate_video_benchmark();
REVOKE ALL ON FUNCTION stg.fn_validate_video_benchmark() FROM PUBLIC;

-- ЭТАП 12. ИТОГОВАЯ ПРОВЕРКА СОЗДАННЫХ ОБЪЕКТОВ

ANALYZE app."Камера";
ANALYZE app."Видеозапись";
ANALYZE app."Событие_камеры";
ANALYZE app."Доступ_к_камере";
ANALYZE app."Инцидент";

SELECT n.nspname AS schema_name,
       c.relname AS table_name,
       c.relrowsecurity AS row_security_enabled,
       c.relforcerowsecurity AS force_row_security
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'app'
  AND c.relname IN ('Камера', 'Видеозапись', 'Событие_камеры',
                    'Доступ_к_камере', 'Инцидент')
ORDER BY c.relname;

SELECT COUNT(*) AS rls_policy_count
FROM pg_policies
WHERE schemaname = 'app';

SELECT trigger_name, event_manipulation, action_timing
FROM information_schema.triggers
WHERE event_object_schema IN ('app', 'stg')
ORDER BY event_object_schema, event_object_table, trigger_name;

SELECT n.nspname AS schema_name,
       p.proname AS function_name,
       p.prosecdef AS security_definer,
       pg_get_userbyid(p.proowner) AS function_owner
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname IN ('app', 'audit')
  AND p.proname IN (
      'set_session_ctx', 'register_video_record', 'change_camera_status',
      'grant_camera_access', 'log_row_change', 'backup_audit_logs',
      'log_login', 'request_temp_privilege', 'check_temp_privilege'
  )
ORDER BY n.nspname, p.proname;

COMMIT;